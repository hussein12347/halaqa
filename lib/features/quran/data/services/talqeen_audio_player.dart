import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:halaqa/features/quran/data/models/reciter_model.dart';
import 'package:halaqa/features/quran/data/services/talqeen_audio_download_service.dart';
import 'package:halaqa/features/quran/data/services/talqeen_audio_utils.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:path_provider/path_provider.dart';
import 'package:qcf_quran_plus/qcf_quran_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Playback configuration for a Quran recitation range.
class RecitationPlaybackConfig {
  final int startSurah;
  final int startAyah;
  final int endSurah;
  final int endAyah;
  final int verseRepeat;
  final int rangeRepeat; // -1 for infinite
  final int verseGapSeconds;
  final int sleepTimerMinutes; // 0 = off

  const RecitationPlaybackConfig({
    required this.startSurah,
    required this.startAyah,
    required this.endSurah,
    required this.endAyah,
    this.verseRepeat = 1,
    this.rangeRepeat = 1,
    this.verseGapSeconds = 0,
    this.sleepTimerMinutes = 0,
  });
}

class _VerseRef {
  final int surah;
  final int ayah;
  const _VerseRef(this.surah, this.ayah);
}

/// Singleton audio controller using local-file preloading + gapless playlist
/// (`setAudioSources` / `addAudioSource`) so Windows `mpv` never hits
/// `lavf: Failed to create file cache` or network stalls between ayahs.
class TalqeenAudioPlayer extends ChangeNotifier {
  TalqeenAudioPlayer._() {
    _initPlayerListeners();
    _loadSavedReciter();
  }

  static final TalqeenAudioPlayer instance = TalqeenAudioPlayer._();

  static const String _reciterPrefKey = 'talqeen_last_reciter_id';

  final AudioPlayer _player = AudioPlayer();
  final Dio _preloadDio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 25),
    ),
  );
  final Map<String, Future<String?>> _inflightDownloads = {};
  Directory? _tempDir;
  StreamSubscription<PlayerState>? _playerStateSub;
  StreamSubscription<int?>? _indexSub;

  ReciterModel _selectedReciter = TalqeenAudioUtils.getById('35');
  RecitationPlaybackConfig? _config;
  List<_VerseRef> _queue = const [];
  int _queueIndex = 0;
  int _appendedCount = 0;
  int _currentVerseRepeat = 1;
  int _currentRangeRepeat = 1;

  bool _isPlaylistMode = false;
  bool _isPlaying = false;
  bool _isLoading = false;
  bool _hasActiveSession = false;
  bool _isWaitingGap = false;
  int _playGeneration = 0;

  Timer? _gapTimer;
  Timer? _sleepTimer;
  int _remainingSleepSeconds = 0;

  ReciterModel get selectedReciter => _selectedReciter;
  RecitationPlaybackConfig? get config => _config;
  bool get isPlaying => _isPlaying;
  bool get isLoading => _isLoading;
  bool get hasActiveSession => _hasActiveSession;
  int get remainingSleepSeconds => _remainingSleepSeconds;

  int? get currentSurah =>
      _hasActiveSession && _queueIndex >= 0 && _queueIndex < _queue.length
      ? _queue[_queueIndex].surah
      : null;

  int? get currentAyah =>
      _hasActiveSession && _queueIndex >= 0 && _queueIndex < _queue.length
      ? _queue[_queueIndex].ayah
      : null;

  static bool get _supportsMediaItem =>
      !kIsWeb && (Platform.isAndroid || Platform.isIOS || Platform.isMacOS);

  void _initPlayerListeners() {
    _indexSub = _player.currentIndexStream.listen((idx) {
      if (!_hasActiveSession || !_isPlaylistMode || idx == null) return;
      if (idx >= 0 && idx < _queue.length && idx != _queueIndex) {
        _queueIndex = idx;
        notifyListeners();
        unawaited(_ensureBufferedAhead(_playGeneration));
      }
    });

    _playerStateSub = _player.playerStateStream.listen((state) {
      if (!_hasActiveSession) return;

      final playingNow = state.playing;
      final loadingNow =
          state.processingState == ProcessingState.loading ||
          state.processingState == ProcessingState.buffering;

      if (_isPlaying != playingNow || _isLoading != loadingNow) {
        _isPlaying = playingNow;
        _isLoading = loadingNow;
        notifyListeners();
      }

      if (state.processingState == ProcessingState.completed) {
        if (_isPlaylistMode) {
          if (_appendedCount >= _queue.length) {
            stop();
          }
        } else if (!_isWaitingGap) {
          _handleVerseCompleted();
        }
      }
    });
  }

  Future<void> _loadSavedReciter() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedId = prefs.getString(_reciterPrefKey);
      if (savedId != null && savedId.isNotEmpty) {
        _selectedReciter = TalqeenAudioUtils.getById(savedId);
        notifyListeners();
      }
    } catch (_) {}
  }

  Future<void> setReciter(ReciterModel reciter) async {
    _selectedReciter = reciter;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_reciterPrefKey, reciter.id);
    } catch (_) {}

    if (_hasActiveSession && _queueIndex < _queue.length) {
      if (_isPlaylistMode) {
        await _startGaplessPlaylist(initialIndex: _queueIndex);
      } else {
        await _playCurrentIndex();
      }
    }
  }

  Future<void> playRange(RecitationPlaybackConfig config) async {
    _cancelTimers();
    _config = config;
    final baseQueue = _buildBaseQueue(
      config.startSurah,
      config.startAyah,
      config.endSurah,
      config.endAyah,
    );
    if (baseQueue.isEmpty) return;

    _hasActiveSession = true;
    _startSleepTimer(config.sleepTimerMinutes);

    final useGaplessPlaylist =
        config.verseGapSeconds == 0 &&
        (kIsWeb || (!Platform.isWindows && !Platform.isLinux));

    if (useGaplessPlaylist) {
      _isPlaylistMode = true;
      _queue = _expandPlaylistQueue(baseQueue, config);
      _queueIndex = 0;
      await _startGaplessPlaylist(initialIndex: 0);
    } else {
      _isPlaylistMode = false;
      _queue = baseQueue;
      _queueIndex = 0;
      _currentVerseRepeat = 1;
      _currentRangeRepeat = 1;
      await _playCurrentIndex();
    }
  }

  List<_VerseRef> _buildBaseQueue(
    int startSurah,
    int startAyah,
    int endSurah,
    int endAyah,
  ) {
    final s1 = startSurah.clamp(1, totalSurahCount);
    final s2 = endSurah.clamp(1, totalSurahCount);

    int fromS = s1;
    int fromA = startAyah;
    int toS = s2;
    int toA = endAyah;

    if (fromS > toS || (fromS == toS && fromA > toA)) {
      fromS = s2;
      fromA = endAyah;
      toS = s1;
      toA = startAyah;
    }

    final result = <_VerseRef>[];
    for (int s = fromS; s <= toS; s++) {
      final maxAyah = getVerseCount(s);
      final firstA = (s == fromS) ? fromA.clamp(1, maxAyah) : 1;
      final lastA = (s == toS) ? toA.clamp(1, maxAyah) : maxAyah;
      for (int a = firstA; a <= lastA; a++) {
        result.add(_VerseRef(s, a));
      }
    }
    return result;
  }

  List<_VerseRef> _expandPlaylistQueue(
    List<_VerseRef> base,
    RecitationPlaybackConfig cfg,
  ) {
    final verseExpanded = <_VerseRef>[];
    for (final v in base) {
      for (int r = 0; r < cfg.verseRepeat; r++) {
        verseExpanded.add(v);
      }
    }
    if (cfg.rangeRepeat <= 1) return verseExpanded;

    final full = <_VerseRef>[];
    final loops = cfg.rangeRepeat.clamp(1, 99);
    for (int i = 0; i < loops; i++) {
      full.addAll(verseExpanded);
    }
    return full;
  }

  AudioSource _buildFileOrUriSource(
    _VerseRef v,
    int index, {
    String? filePath,
    String? url,
  }) {
    final mediaTag = _supportsMediaItem
        ? MediaItem(
            id: '${_selectedReciter.id}_${v.surah}_${v.ayah}_$index',
            album: _selectedReciter.nameAr,
            title: '${getSurahNameArabic(v.surah)} (${v.ayah})',
            artist: _selectedReciter.nameAr,
          )
        : null;

    if (filePath != null) {
      return mediaTag != null
          ? AudioSource.file(filePath, tag: mediaTag)
          : AudioSource.file(filePath);
    }
    return mediaTag != null
        ? AudioSource.uri(Uri.parse(url!), tag: mediaTag)
        : AudioSource.uri(Uri.parse(url!));
  }

  bool _isBufferingAhead = false;

  Future<void> _startGaplessPlaylist({required int initialIndex}) async {
    final gen = ++_playGeneration;
    _isLoading = true;
    _isPlaying = true;
    _appendedCount = 0;
    notifyListeners();

    try {
      // Download/resolve the first ayah to a local file before starting so
      // Windows mpv never streams over HTTPS or logs lavf cache errors.
      final startIdx = initialIndex.clamp(0, _queue.length - 1);
      final firstVerse = _queue[startIdx];
      final firstFile = await _resolveOrDownloadToTemp(
        firstVerse,
        _selectedReciter,
      );
      if (gen != _playGeneration || !_hasActiveSession) return;

      final firstUrl = TalqeenAudioUtils.getAudioUrl(
        _selectedReciter,
        firstVerse.surah,
        firstVerse.ayah,
      );
      if (firstFile == null && firstUrl == null) {
        await stop();
        return;
      }

      final firstSource = _buildFileOrUriSource(
        firstVerse,
        startIdx,
        filePath: firstFile,
        url: firstUrl,
      );

      await _player.setLoopMode(
        (_config?.rangeRepeat == -1) ? LoopMode.all : LoopMode.off,
      );
      await _player.setAudioSources([firstSource]);
      if (gen != _playGeneration || !_hasActiveSession) return;

      _queueIndex = startIdx;
      _appendedCount = startIdx + 1;

      unawaited(_ensureBufferedAhead(gen));
      await _player.play();
    } catch (_) {
      if (gen != _playGeneration || !_hasActiveSession) return;
      _isLoading = false;
      _isPlaying = false;
      notifyListeners();
    }
  }

  Future<void> _ensureBufferedAhead(int gen) async {
    if (_isBufferingAhead) return;
    _isBufferingAhead = true;
    try {
      const windowAhead = 4;
      while (gen == _playGeneration &&
          _hasActiveSession &&
          _isPlaylistMode &&
          _appendedCount < _queue.length &&
          _appendedCount <= _queueIndex + windowAhead) {
        final idx = _appendedCount;
        final v = _queue[idx];
        final filePath = await _resolveOrDownloadToTemp(v, _selectedReciter);
        if (gen != _playGeneration || !_hasActiveSession) break;

        final url = TalqeenAudioUtils.getAudioUrl(
          _selectedReciter,
          v.surah,
          v.ayah,
        );
        if (filePath != null || url != null) {
          final source = _buildFileOrUriSource(
            v,
            idx,
            filePath: filePath,
            url: url,
          );
          await _player.addAudioSource(source);
        }
        _appendedCount = idx + 1;
      }
    } finally {
      _isBufferingAhead = false;
    }
  }

  Future<void> _playCurrentIndex() async {
    if (_queueIndex < 0 || _queueIndex >= _queue.length) {
      await stop();
      return;
    }

    final gen = ++_playGeneration;
    final verse = _queue[_queueIndex];
    final url = TalqeenAudioUtils.getAudioUrl(
      _selectedReciter,
      verse.surah,
      verse.ayah,
    );
    if (url == null) {
      _handleVerseCompleted();
      return;
    }

    _isLoading = true;
    _isPlaying = true;
    notifyListeners();

    try {
      final filePath = await _resolveOrDownloadToTemp(verse, _selectedReciter);
      if (gen != _playGeneration || !_hasActiveSession) return;

      final source = _buildFileOrUriSource(
        verse,
        _queueIndex,
        filePath: filePath,
        url: url,
      );

      await _player.setLoopMode(LoopMode.off);
      await _player.setAudioSource(source);
      if (gen != _playGeneration || !_hasActiveSession) return;
      unawaited(_preloadAhead(_queueIndex + 1, gen));
      await _player.play();
    } catch (_) {
      if (gen != _playGeneration || !_hasActiveSession) return;
      _isLoading = false;
      _isPlaying = false;
      notifyListeners();
    }
  }

  Future<Directory> _getTempDir() async {
    return _tempDir ??= await getTemporaryDirectory();
  }

  String _preloadFileName(String reciterId, int surah, int ayah) {
    final code = TalqeenAudioUtils.getAudioFileCode(surah, ayah);
    return 'talqeen_preload_${reciterId}_$code.mp3';
  }

  Future<String?> _getExistingPreloadPath(
    String reciterId,
    int surah,
    int ayah,
  ) async {
    final dir = await _getTempDir();
    final path =
        '${dir.path}${Platform.pathSeparator}${_preloadFileName(reciterId, surah, ayah)}';
    final file = File(path);
    if (await file.exists() && await file.length() > 0) {
      return path;
    }
    return null;
  }

  Future<String?> _resolveOrDownloadToTemp(
    _VerseRef verse,
    ReciterModel reciter,
  ) async {
    final local = await TalqeenAudioDownloadService.instance.getLocalAudioPath(
      reciter.id,
      verse.surah,
      verse.ayah,
    );
    if (local != null) return local;

    final existing = await _getExistingPreloadPath(
      reciter.id,
      verse.surah,
      verse.ayah,
    );
    if (existing != null) return existing;

    final key = '${reciter.id}_${verse.surah}_${verse.ayah}';
    final inflight = _inflightDownloads[key];
    if (inflight != null) return inflight;

    final future = _downloadToTemp(verse, reciter);
    _inflightDownloads[key] = future;
    try {
      return await future;
    } finally {
      _inflightDownloads.remove(key);
    }
  }

  Future<String?> _downloadToTemp(_VerseRef verse, ReciterModel reciter) async {
    final url = TalqeenAudioUtils.getAudioUrl(
      reciter,
      verse.surah,
      verse.ayah,
    );
    if (url == null) return null;

    try {
      final dir = await _getTempDir();
      final targetPath =
          '${dir.path}${Platform.pathSeparator}${_preloadFileName(reciter.id, verse.surah, verse.ayah)}';
      final partPath = '$targetPath.part';
      await _preloadDio.download(url, partPath, deleteOnError: true);
      final partFile = File(partPath);
      if (await partFile.exists()) {
        await partFile.rename(targetPath);
        return targetPath;
      }
    } catch (_) {}
    return null;
  }

  Future<void> _preloadAhead(int startIndex, int gen) async {
    const aheadCount = 2;
    for (int offset = 0; offset < aheadCount; offset++) {
      final idx = startIndex + offset;
      if (gen != _playGeneration || !_hasActiveSession || idx >= _queue.length) {
        return;
      }
      await _resolveOrDownloadToTemp(_queue[idx], _selectedReciter);
    }
  }

  Future<void> _clearPreloadedFiles() async {
    try {
      final dir = await _getTempDir();
      await for (final entity in dir.list(followLinks: false)) {
        if (entity is File &&
            entity.uri.pathSegments.last.startsWith('talqeen_preload_')) {
          await entity.delete();
        }
      }
    } catch (_) {}
  }

  void _handleVerseCompleted() {
    final cfg = _config;
    if (cfg == null || !_hasActiveSession) return;

    void advance() {
      if (!_hasActiveSession) return;

      if (_currentVerseRepeat < cfg.verseRepeat) {
        _currentVerseRepeat++;
        _playCurrentIndex();
        return;
      }

      _currentVerseRepeat = 1;
      if (_queueIndex + 1 < _queue.length) {
        _queueIndex++;
        _playCurrentIndex();
        return;
      }

      if (cfg.rangeRepeat == -1 || _currentRangeRepeat < cfg.rangeRepeat) {
        _currentRangeRepeat++;
        _queueIndex = 0;
        _playCurrentIndex();
        return;
      }

      stop();
    }

    if (cfg.verseGapSeconds > 0) {
      _isWaitingGap = true;
      _gapTimer?.cancel();
      _gapTimer = Timer(Duration(seconds: cfg.verseGapSeconds), () {
        _isWaitingGap = false;
        advance();
      });
    } else {
      advance();
    }
  }

  void _startSleepTimer(int minutes) {
    _sleepTimer?.cancel();
    if (minutes <= 0) {
      _remainingSleepSeconds = 0;
      return;
    }

    _remainingSleepSeconds = minutes * 60;
    _sleepTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSleepSeconds <= 1) {
        timer.cancel();
        _remainingSleepSeconds = 0;
        stop();
      } else {
        _remainingSleepSeconds--;
        notifyListeners();
      }
    });
  }

  Future<void> pause() async {
    _gapTimer?.cancel();
    _isWaitingGap = false;
    await _player.pause();
    _isPlaying = false;
    notifyListeners();
  }

  Future<void> resume() async {
    if (!_hasActiveSession) return;
    await _player.play();
    _isPlaying = true;
    notifyListeners();
  }

  Future<void> nextVerse() async {
    if (!_hasActiveSession || _queue.isEmpty) return;
    if (_isPlaylistMode) {
      await _player.seekToNext();
      return;
    }
    _gapTimer?.cancel();
    _isWaitingGap = false;
    _currentVerseRepeat = 1;
    if (_queueIndex + 1 < _queue.length) {
      _queueIndex++;
      await _playCurrentIndex();
    }
  }

  Future<void> previousVerse() async {
    if (!_hasActiveSession || _queue.isEmpty) return;
    if (_isPlaylistMode) {
      await _player.seekToPrevious();
      return;
    }
    _gapTimer?.cancel();
    _isWaitingGap = false;
    _currentVerseRepeat = 1;
    if (_queueIndex > 0) {
      _queueIndex--;
      await _playCurrentIndex();
    }
  }

  Future<void> stop() async {
    _playGeneration++;
    _cancelTimers();
    _hasActiveSession = false;
    _isPlaylistMode = false;
    _isPlaying = false;
    _isLoading = false;
    _isWaitingGap = false;
    _appendedCount = 0;
    _queue = const [];
    _queueIndex = 0;
    await _player.setLoopMode(LoopMode.off);
    await _player.stop();
    unawaited(_clearPreloadedFiles());
    notifyListeners();
  }

  void _cancelTimers() {
    _gapTimer?.cancel();
    _gapTimer = null;
    _sleepTimer?.cancel();
    _sleepTimer = null;
    _remainingSleepSeconds = 0;
  }

  @override
  void dispose() {
    _cancelTimers();
    _indexSub?.cancel();
    _playerStateSub?.cancel();
    _player.dispose();
    super.dispose();
  }
}
