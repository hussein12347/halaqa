import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:halaqa/features/quran/data/models/reciter_model.dart';
import 'package:halaqa/features/quran/data/services/talqeen_audio_utils.dart';
import 'package:path_provider/path_provider.dart';
import 'package:qcf_quran_plus/qcf_quran_plus.dart';

enum AudioDownloadStatus { idle, downloading, paused, completed, error }

class _DownloadVerseRef {
  final int surah;
  final int ayah;
  final String code;
  const _DownloadVerseRef(this.surah, this.ayah, this.code);
}

/// Manages offline Talqeen-style verse MP3 downloads per reciter with pause,
/// resume, cancel, progress tracking, and deletion.
class TalqeenAudioDownloadService extends ChangeNotifier {
  TalqeenAudioDownloadService._();

  static final TalqeenAudioDownloadService instance =
      TalqeenAudioDownloadService._();

  final Dio _dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 45),
    ),
  );

  final Map<String, Set<String>> _cache = {};
  Directory? _baseDir;

  AudioDownloadStatus _status = AudioDownloadStatus.idle;
  ReciterModel? _activeReciter;
  int _startSurah = 1;
  int _endSurah = 114;
  int _completedCount = 0;
  int _totalCount = 0;
  int _currentSurah = 1;
  int _currentAyah = 1;
  String? _errorMessage;

  CancelToken? _cancelToken;
  bool _isPaused = false;
  bool _isCancelled = false;

  AudioDownloadStatus get status => _status;
  ReciterModel? get activeReciter => _activeReciter;
  int get startSurah => _startSurah;
  int get endSurah => _endSurah;
  int get completedCount => _completedCount;
  int get totalCount => _totalCount;
  int get currentSurah => _currentSurah;
  int get currentAyah => _currentAyah;
  String? get errorMessage => _errorMessage;

  double get progress =>
      _totalCount > 0 ? (_completedCount / _totalCount).clamp(0.0, 1.0) : 0.0;

  bool get isDownloading => _status == AudioDownloadStatus.downloading;
  bool get isPaused => _status == AudioDownloadStatus.paused;

  Future<Directory> _getBaseDir() async {
    if (_baseDir != null) return _baseDir!;
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory('${docs.path}${Platform.pathSeparator}talqeen_audio');
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    _baseDir = dir;
    return dir;
  }

  Future<Directory> _getReciterDir(String reciterId) async {
    final base = await _getBaseDir();
    final dir = Directory('${base.path}${Platform.pathSeparator}$reciterId');
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  /// Returns the local MP3 file path if already downloaded, or `null` otherwise.
  Future<String?> getLocalAudioPath(
    String reciterId,
    int surah,
    int ayah,
  ) async {
    final base = await _getBaseDir();
    final code = TalqeenAudioUtils.getAudioFileCode(surah, ayah);
    final path =
        '${base.path}${Platform.pathSeparator}$reciterId${Platform.pathSeparator}$code.mp3';
    final file = File(path);
    if (await file.exists() && await file.length() > 0) {
      return path;
    }
    return null;
  }

  /// Returns the set of downloaded `SSSVVV` codes for [reciterId].
  Future<Set<String>> getDownloadedCodes(
    String reciterId, {
    bool forceRefresh = false,
  }) async {
    if (!forceRefresh && _cache.containsKey(reciterId)) {
      return _cache[reciterId]!;
    }
    final base = await _getBaseDir();
    final dir = Directory('${base.path}${Platform.pathSeparator}$reciterId');
    final codes = <String>{};
    if (await dir.exists()) {
      await for (final entity in dir.list(followLinks: false)) {
        if (entity is File && entity.path.endsWith('.mp3')) {
          final name = entity.uri.pathSegments.last;
          if (name.length >= 10) {
            codes.add(name.substring(0, 6));
          }
        }
      }
    }
    _cache[reciterId] = codes;
    return codes;
  }

  /// Returns downloaded ayah counts keyed by reciter ID.
  Future<Map<String, int>> getAllRecitersDownloadedCounts() async {
    final result = <String, int>{};
    for (final reciter in TalqeenAudioUtils.reciters) {
      final codes = await getDownloadedCodes(reciter.id);
      if (codes.isNotEmpty) {
        result[reciter.id] = codes.length;
      }
    }
    return result;
  }

  /// Downloads all ayahs from [startSurah] to [endSurah] (inclusive) for [reciter].
  Future<void> downloadSurahRange(
    ReciterModel reciter,
    int startSurah,
    int endSurah,
  ) async {
    if (_status == AudioDownloadStatus.downloading) {
      await cancelDownload();
    }

    _activeReciter = reciter;
    _startSurah = startSurah.clamp(1, totalSurahCount);
    _endSurah = endSurah.clamp(1, totalSurahCount);
    if (_startSurah > _endSurah) {
      final tmp = _startSurah;
      _startSurah = _endSurah;
      _endSurah = tmp;
    }

    _isPaused = false;
    _isCancelled = false;
    _errorMessage = null;
    _status = AudioDownloadStatus.downloading;

    final queue = <_DownloadVerseRef>[];
    for (int s = _startSurah; s <= _endSurah; s++) {
      final count = getVerseCount(s);
      for (int a = 1; a <= count; a++) {
        queue.add(_DownloadVerseRef(s, a, TalqeenAudioUtils.getAudioFileCode(s, a)));
      }
    }

    _totalCount = queue.length;
    _completedCount = 0;
    notifyListeners();

    final reciterDir = await _getReciterDir(reciter.id);
    final downloadedSet = await getDownloadedCodes(reciter.id, forceRefresh: true);

    for (final item in queue) {
      if (_isCancelled || _isPaused) break;

      _currentSurah = item.surah;
      _currentAyah = item.ayah;

      final targetPath =
          '${reciterDir.path}${Platform.pathSeparator}${item.code}.mp3';
      final tempPath = '$targetPath.part';
      final targetFile = File(targetPath);

      if (downloadedSet.contains(item.code) &&
          await targetFile.exists() &&
          await targetFile.length() > 0) {
        _completedCount++;
        notifyListeners();
        continue;
      }

      final url = TalqeenAudioUtils.getAudioUrl(reciter, item.surah, item.ayah);
      if (url == null) {
        _completedCount++;
        notifyListeners();
        continue;
      }

      try {
        _cancelToken = CancelToken();
        await _dio.download(
          url,
          tempPath,
          cancelToken: _cancelToken,
          deleteOnError: true,
        );
        if (_isCancelled || _isPaused) {
          final tmp = File(tempPath);
          if (await tmp.exists()) await tmp.delete();
          break;
        }
        final tmp = File(tempPath);
        if (await tmp.exists()) {
          await tmp.rename(targetPath);
          downloadedSet.add(item.code);
        }
        _completedCount++;
        notifyListeners();
      } on DioException catch (e) {
        final tmp = File(tempPath);
        if (await tmp.exists()) await tmp.delete();
        if (CancelToken.isCancel(e)) {
          break;
        }
        _status = AudioDownloadStatus.error;
        _errorMessage = e.message ?? 'Download failed';
        notifyListeners();
        return;
      } catch (e) {
        final tmp = File(tempPath);
        if (await tmp.exists()) await tmp.delete();
        _status = AudioDownloadStatus.error;
        _errorMessage = e.toString();
        notifyListeners();
        return;
      }
    }

    if (_isCancelled) {
      _status = AudioDownloadStatus.idle;
      _completedCount = 0;
      _totalCount = 0;
      notifyListeners();
    } else if (_isPaused) {
      _status = AudioDownloadStatus.paused;
      notifyListeners();
    } else if (_status == AudioDownloadStatus.downloading) {
      _status = AudioDownloadStatus.completed;
      notifyListeners();
    }
  }

  Future<void> pauseDownload() async {
    if (_status != AudioDownloadStatus.downloading) return;
    _isPaused = true;
    _cancelToken?.cancel('paused');
    _status = AudioDownloadStatus.paused;
    notifyListeners();
  }

  Future<void> resumeDownload() async {
    if (_status != AudioDownloadStatus.paused || _activeReciter == null) return;
    await downloadSurahRange(_activeReciter!, _startSurah, _endSurah);
  }

  Future<void> cancelDownload() async {
    _isCancelled = true;
    _isPaused = false;
    _cancelToken?.cancel('cancelled');
    _status = AudioDownloadStatus.idle;
    _completedCount = 0;
    _totalCount = 0;
    notifyListeners();
  }

  Future<void> deleteSurah(String reciterId, int surah) async {
    final base = await _getBaseDir();
    final dirPath = '${base.path}${Platform.pathSeparator}$reciterId';
    final count = getVerseCount(surah);
    final codes = await getDownloadedCodes(reciterId);

    for (int a = 1; a <= count; a++) {
      final code = TalqeenAudioUtils.getAudioFileCode(surah, a);
      final file = File('$dirPath${Platform.pathSeparator}$code.mp3');
      if (await file.exists()) {
        await file.delete();
      }
      codes.remove(code);
    }
    notifyListeners();
  }

  Future<void> deleteAllForReciter(String reciterId) async {
    if (_activeReciter?.id == reciterId &&
        (_status == AudioDownloadStatus.downloading ||
            _status == AudioDownloadStatus.paused)) {
      await cancelDownload();
    }
    final base = await _getBaseDir();
    final dir = Directory('${base.path}${Platform.pathSeparator}$reciterId');
    if (await dir.exists()) {
      await dir.delete(recursive: true);
    }
    _cache[reciterId] = <String>{};
    notifyListeners();
  }
}

