import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:halaqa/core/utils/assets.dart';
import 'package:halaqa/features/quran/data/services/quranlab_model_provider.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:qcf_quran_plus/qcf_quran_plus.dart';
import 'package:quran_tarteel/quran_tarteel.dart';
import 'package:quranlab_tajweedformer_record/quranlab_tajweedformer_record.dart';

/// Individual word observation recorded during a Tasmee' session.
class TasmeeMistakeItem {
  final int surah;
  final int ayah;
  final int wordIndex;
  final String wordText;
  final WordEvaluationVerdict verdict;
  final String? ruleName;
  final String? spokenText;
  final String? expectedText;
  final List<ReciterError> details;

  const TasmeeMistakeItem({
    required this.surah,
    required this.ayah,
    required this.wordIndex,
    required this.wordText,
    required this.verdict,
    this.ruleName,
    this.spokenText,
    this.expectedText,
    this.details = const [],
  });
}

/// Summary report produced at the end of a Tasmee' session.
class TasmeeReportSummary {
  final int startSurah;
  final int startAyah;
  final int endSurah;
  final int endAyah;
  final Duration duration;
  final int correctCount;
  final int warningCount;
  final int missedCount;
  final List<TasmeeMistakeItem> mistakes;

  const TasmeeReportSummary({
    required this.startSurah,
    required this.startAyah,
    required this.endSurah,
    required this.endAyah,
    required this.duration,
    required this.correctCount,
    required this.warningCount,
    required this.missedCount,
    required this.mistakes,
  });

  int get totalEvaluated => correctCount + warningCount + missedCount;

  double get accuracy =>
      totalEvaluated > 0 ? (correctCount / totalEvaluated).clamp(0.0, 1.0) : 0;
}

/// Real-time Talqeen-style Tasmee' (recitation tracking & Tajweed checking)
/// powered by `quran_tarteel` (`QuranScorer` + `TajweedSessionBinder`).
class QuranTasmeeService extends ChangeNotifier {
  QuranTasmeeService._();

  static final QuranTasmeeService instance = QuranTasmeeService._();

  final AudioPlayer _alertPlayer = AudioPlayer();
  DateTime? _lastAlertAt;
  QuranScorer? _scorer;
  TajweedSessionBinder? _binder;
  TajweedRecorder? _recorder;
  TajweedSession? _session;
  StreamSubscription<WordMatchedEvent>? _wordSub;
  StreamSubscription<AutoReanchorEvent>? _reanchorSub;

  bool _isPreparing = false;
  bool _isRecording = false;
  bool _hideWords = false;
  bool _isTajweedCheck = false;
  double? _downloadProgress;
  String? _errorMessage;

  int _startSurah = 1;
  int _startAyah = 1;
  int? _targetEndSurah;
  int? _targetEndAyah;
  DateTime? _startedAt;

  int? _currentSurah;
  int? _currentAyah;
  int _correctCount = 0;
  int _warningCount = 0;
  int _missedCount = 0;
  String? _lastTajweedFeedback;

  TasmeeReportSummary? _pendingReport;
  final List<TasmeeMistakeItem> _mistakes = [];

  List<TasmeeMistakeItem> get mistakes => List.unmodifiable(_mistakes);

  /// Keyed by `"$surah-$ayah-$wordIndex"`.
  final Map<String, WordEvaluationVerdict> _evaluatedWords = {};
  final Map<int, Map<int, List<String>>> _wordsCache = {};
  List<WordHighlight> _hiddenRangeCache = const [];
  List<WordHighlight>? _cachedBuiltHighlights;

  bool get isPreparing => _isPreparing;
  bool get isRecording => _isRecording;
  bool get isActive => _isPreparing || _isRecording;
  bool get hideWords => _hideWords;
  bool get isTajweedCheck => _isTajweedCheck;
  double? get downloadProgress => _downloadProgress;
  String? get errorMessage => _errorMessage;

  int? get currentSurah => _currentSurah;
  int? get currentAyah => _currentAyah;
  int get correctCount => _correctCount;
  int get warningCount => _warningCount;
  int get missedCount => _missedCount;
  String? get lastTajweedFeedback => _lastTajweedFeedback;

  TasmeeReportSummary? consumePendingReport() {
    final report = _pendingReport;
    _pendingReport = null;
    return report;
  }

  Future<void> startTasmee({
    required int startSurah,
    required int startAyah,
    int? endSurah,
    int? endAyah,
    bool hideWords = false,
    bool tajweedCheck = false,
  }) async {
    if (isActive) {
      await stopTasmee(emitReport: false);
    }

    _isPreparing = true;
    _isRecording = false;
    _hideWords = hideWords;
    _isTajweedCheck = tajweedCheck;
    _downloadProgress = null;
    _errorMessage = null;
    _pendingReport = null;
    _startSurah = startSurah;
    _startAyah = startAyah;
    _targetEndSurah = endSurah;
    _targetEndAyah = endAyah;
    _startedAt = DateTime.now();

    _currentSurah = startSurah;
    _currentAyah = startAyah;
    _correctCount = 0;
    _warningCount = 0;
    _missedCount = 0;
    _lastTajweedFeedback = null;
    _mistakes.clear();
    _evaluatedWords.clear();
    _hiddenRangeCache = _buildHiddenRangeCache();
    _cachedBuiltHighlights = null;
    notifyListeners();

    try {
      await QuranLabModelProvider.instance.ensureInitialized(
        onModelProgress: (done, total) {
          if (total <= 0) return;
          _downloadProgress = (done / total).clamp(0.0, 1.0);
          notifyListeners();
        },
      );

      final model = QuranLabModelProvider.instance.model!;
      final repo = QuranLabModelProvider.instance.repository!;

      final scorer = QuranScorer(
        repository: repo,
        isTajweed: _isTajweedCheck,
        config: TrackerConfig(
          enableAutoReanchor: true,
          tajweed: TajweedConfig(
            checkTashkeel: true,
            checkMadd: true,
            checkGhunnah: true,
            checkShaddah: true,
            checkQalqalah: true,
            qalqalahTau: TajweedTakeDecoder.resolveValidatedQalqalahTau(model),
          ),
        ),
      );
      await scorer.initialize();
      scorer.setTargetAyah(startSurah, startAyah);

      _scorer = scorer;

      _wordSub = scorer.onWordEvaluated.listen(_onWordEvaluated);
      _reanchorSub = scorer.onAutoReanchored.listen((event) {
        _currentSurah = event.surah;
        _currentAyah = event.ayah;
        notifyListeners();
      });

      final binder = TajweedSessionBinder(
        vocab: model.tokens,
        scorer: scorer,
        onError: (err, _) {
          _errorMessage = err.toString();
          notifyListeners();
        },
      );
      _binder = binder;

      const options = TajweedSessionOptions(
        heads: TajweedTakeDecoder.activeHeads,
        topK: TajweedTakeDecoder.defaultTopK,
      );

      if (!kIsWeb && (Platform.isWindows || Platform.isLinux)) {
        _recorder = TajweedRecorder();
        _session = await _recorder!.start(model, options: options);
      } else {
        _session = await model.listen(options: options);
      }

      await binder.attach(_session!);

      _startedAt = DateTime.now();
      _isPreparing = false;
      _isRecording = true;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      await stopTasmee(keepError: true, emitReport: false);
    }
  }

  void _onWordEvaluated(WordMatchedEvent event) {
    _currentSurah = event.surah;
    _currentAyah = event.ayah;
    final key = '${event.surah}-${event.ayah}-${event.wordInAyah}';
    _evaluatedWords[key] = event.verdict;
    _cachedBuiltHighlights = null;

    final words = _getWords(event.surah, event.ayah);
    final wordText = event.wordInAyah >= 0 && event.wordInAyah < words.length
        ? words[event.wordInAyah]
        : '';

    switch (event.verdict) {
      case WordEvaluationVerdict.correct:
        _correctCount++;
      case WordEvaluationVerdict.tajweedWarning:
        _warningCount++;
        final errs = event.tajweedErrors;
        final ruleName =
            (errs != null && errs.isNotEmpty)
                ? errs.first.expectedRule?.toString()
                : null;
        _lastTajweedFeedback = ruleName;
        _mistakes.add(
          TasmeeMistakeItem(
            surah: event.surah,
            ayah: event.ayah,
            wordIndex: event.wordInAyah,
            wordText: wordText,
            verdict: event.verdict,
            ruleName: ruleName,
            spokenText: event.cleanAsr,
            expectedText: event.expectedPhonemes,
            details: errs ?? const [],
          ),
        );
      case WordEvaluationVerdict.skipped:
        _missedCount++;
        _mistakes.add(
          TasmeeMistakeItem(
            surah: event.surah,
            ayah: event.ayah,
            wordIndex: event.wordInAyah,
            wordText: wordText,
            verdict: event.verdict,
            spokenText: event.cleanAsr,
            expectedText: event.expectedPhonemes,
          ),
        );
        unawaited(_playMissedAlert());
    }

    // Auto-finish if the target end surah & ayah's last word was reached.
    final endS = _targetEndSurah;
    final endA = _targetEndAyah;
    if (endS != null &&
        endA != null &&
        event.surah == endS &&
        event.ayah == endA &&
        words.isNotEmpty &&
        event.wordInAyah >= words.length - 1) {
      unawaited(stopTasmee(emitReport: true));
      return;
    }

    notifyListeners();
  }

  Future<void> _playMissedAlert() async {
    final now = DateTime.now();
    if (_lastAlertAt != null &&
        now.difference(_lastAlertAt!) < const Duration(milliseconds: 700)) {
      return;
    }
    _lastAlertAt = now;

    try {
      final assetPath = !kIsWeb && Platform.isWindows
          ? AppAssets.errorSoundWindowsMp3
          : AppAssets.errorSoundMp3;

      final supportsTag =
          !kIsWeb &&
          (Platform.isAndroid || Platform.isIOS || Platform.isMacOS);
      final source = supportsTag
          ? AudioSource.asset(
              assetPath,
              tag: const MediaItem(
                id: 'quran_error_sound',
                title: 'Tasmee Alert',
              ),
            )
          : AudioSource.asset(assetPath);

      await _alertPlayer.setAudioSource(source);
      await _alertPlayer.play();
    } catch (_) {
      // Ignore alert playback errors so Tasmee' tracking continues uninterrupted.
    }
  }

  void toggleHideWords() {
    _hideWords = !_hideWords;
    _cachedBuiltHighlights = null;
    notifyListeners();
  }

  Future<void> toggleTajweedCheck() async {
    _isTajweedCheck = !_isTajweedCheck;
    _scorer?.setTajweedMode(_isTajweedCheck);
    notifyListeners();
  }

  List<WordHighlight> _buildHiddenRangeCache() {
    final endS = _targetEndSurah ?? _startSurah;
    final endA = _targetEndAyah ?? getVerseCount(endS);
    final hidden = <WordHighlight>[];

    for (int s = _startSurah; s <= endS; s++) {
      final maxA = getVerseCount(s);
      final firstA = (s == _startSurah) ? _startAyah.clamp(1, maxA) : 1;
      final lastA = (s == endS) ? endA.clamp(1, maxA) : maxA;
      for (int a = firstA; a <= lastA; a++) {
        final count = _getWords(s, a).length;
        for (int w = 0; w < count; w++) {
          hidden.add(
            WordHighlight(
              surah: s,
              verseNumber: a,
              wordIndex: w,
              textColor: Colors.transparent,
            ),
          );
        }
      }
    }
    return hidden;
  }

  /// Returns the [TasmeeMistakeItem] for a yellow/red word if one was recorded.
  TasmeeMistakeItem? getEvaluatedWordError(
    int surah,
    int ayah,
    int wordIndex,
  ) {
    final key = '$surah-$ayah-$wordIndex';
    final verdict = _evaluatedWords[key];
    if (verdict == null || verdict == WordEvaluationVerdict.correct) {
      return null;
    }
    for (final m in _mistakes) {
      if (m.surah == surah && m.ayah == ayah && m.wordIndex == wordIndex) {
        return m;
      }
    }
    return null;
  }

  /// Builds [WordHighlight] list for the entire selected Tasmee' range so fast
  /// swiping across pages never flashes unhidden words.
  List<WordHighlight> buildWordHighlightsForPage(int pageNumber) {
    if (!isActive) return const [];
    if (_cachedBuiltHighlights != null) return _cachedBuiltHighlights!;

    final result = <WordHighlight>[];

    if (_hideWords) {
      for (final h in _hiddenRangeCache) {
        final key = '${h.surah}-${h.verseNumber}-${h.wordIndex}';
        if (!_evaluatedWords.containsKey(key)) {
          result.add(h);
        }
      }
    }

    for (final entry in _evaluatedWords.entries) {
      final parts = entry.key.split('-');
      if (parts.length != 3) continue;
      final surah = int.tryParse(parts[0]);
      final ayah = int.tryParse(parts[1]);
      final wordIdx = int.tryParse(parts[2]);
      if (surah == null || ayah == null || wordIdx == null) continue;

      final Color bg = switch (entry.value) {
        WordEvaluationVerdict.correct => Colors.green.withValues(alpha: 0.35),
        WordEvaluationVerdict.tajweedWarning =>
          Colors.amber.withValues(alpha: 0.42),
        WordEvaluationVerdict.skipped => Colors.red.withValues(alpha: 0.38),
      };

      result.add(
        WordHighlight(
          surah: surah,
          verseNumber: ayah,
          wordIndex: wordIdx,
          backgroundColor: bg,
        ),
      );
    }

    _cachedBuiltHighlights = List<WordHighlight>.unmodifiable(result);
    return _cachedBuiltHighlights!;
  }

  List<String> _getWords(int surah, int ayah) {
    final surahMap = _wordsCache.putIfAbsent(surah, () => {});
    return surahMap.putIfAbsent(ayah, () {
      final text = getVerse(surah, ayah).replaceAll('\n', ' ').trim();
      final nonWordRegex = RegExp(
        r'^[\d٠-٩۩۞ۤ\u06D6-\u06DC\u06DE\u06E4\u06E9]+$',
      );
      return text
          .split(RegExp(r'\s+'))
          .where((w) => w.isNotEmpty && !nonWordRegex.hasMatch(w))
          .toList(growable: false);
    });
  }

  Future<void> stopTasmee({
    bool keepError = false,
    bool emitReport = true,
  }) async {
    final wasRecording = _isRecording;
    final duration = _startedAt != null
        ? DateTime.now().difference(_startedAt!)
        : Duration.zero;

    _isPreparing = false;
    _isRecording = false;
    _hiddenRangeCache = const [];
    _cachedBuiltHighlights = null;
    if (!keepError) _errorMessage = null;

    await _wordSub?.cancel();
    _wordSub = null;
    await _reanchorSub?.cancel();
    _reanchorSub = null;

    try {
      if (_recorder != null) {
        await _recorder!.stop();
      } else if (_session != null && _binder != null) {
        await _binder!.finishAndFlush(_session!);
      } else if (_session != null) {
        await _session!.cancel();
      }
    } catch (_) {}

    _recorder = null;
    _session = null;
    _binder?.dispose();
    _binder = null;
    _scorer?.dispose();
    _scorer = null;

    if (emitReport && wasRecording && (_correctCount + _warningCount + _missedCount > 0)) {
      _pendingReport = TasmeeReportSummary(
        startSurah: _startSurah,
        startAyah: _startAyah,
        endSurah: _currentSurah ?? _targetEndSurah ?? _startSurah,
        endAyah: _currentAyah ?? _targetEndAyah ?? _startAyah,
        duration: duration,
        correctCount: _correctCount,
        warningCount: _warningCount,
        missedCount: _missedCount,
        mistakes: List<TasmeeMistakeItem>.unmodifiable(_mistakes),
      );
    }

    notifyListeners();
  }
}
