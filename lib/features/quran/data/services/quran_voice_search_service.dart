import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:halaqa/features/quran/data/services/quranlab_model_provider.dart';
import 'package:quran_tarteel/quran_tarteel.dart';
import 'package:quranlab_tajweedformer_record/quranlab_tajweedformer_record.dart';

/// Manages real-time phonetic voice search across all 6,236 ayahs using `quran_tarteel`.
class QuranVoiceSearchService {
  QuranVoiceSearchService._();

  static final QuranVoiceSearchService instance = QuranVoiceSearchService._();

  VoiceSearchController? _searchCtrl;
  TajweedRecorder? _recorder;
  TajweedSession? _session;
  StreamSubscription<TranscriptionResult>? _decodeSub;
  bool _isSearching = false;

  bool get isSearching => _isSearching;
  bool get isModelReady =>
      QuranLabModelProvider.instance.isReady && (_searchCtrl?.isLoaded ?? false);

  Future<void> startVoiceSearch({
    void Function(int done, int total)? onModelProgress,
    required void Function(AyahSearchMatch match) onMatchFound,
    required void Function(String error) onError,
  }) async {
    if (_isSearching) return;
    _isSearching = true;

    try {
      await QuranLabModelProvider.instance.ensureInitialized(
        onModelProgress: onModelProgress,
      );
      if (!_isSearching) return;

      final model = QuranLabModelProvider.instance.model!;
      final repo = QuranLabModelProvider.instance.repository!;

      _searchCtrl ??= VoiceSearchController(
        repository: repo,
        useAdaptiveErrorRatio: true,
        allowSuffixFallback: true,
      );
      await _searchCtrl!.startSearch();

      const options = TajweedSessionOptions(
        heads: TajweedTakeDecoder.wordOnlyHeads,
        topK: TajweedTakeDecoder.defaultTopK,
        endOnSilenceMs: 1500,
      );

      if (!kIsWeb && (Platform.isWindows || Platform.isLinux)) {
        _recorder = TajweedRecorder();
        _session = await _recorder!.start(model, options: options);
      } else {
        _session = await model.listen(options: options);
      }

      if (!_isSearching) {
        await stopVoiceSearch();
        return;
      }

      _decodeSub = TajweedTakeDecoder.decodeSessionStream(
        _session!,
        vocab: model.tokens,
        requireQalqalahHead: false,
      ).listen(
        (res) async {
          if (!_isSearching) return;
          if (res.text.isNotEmpty) {
            final result = await _searchCtrl!.processRealtime(res.text);
            if (!_isSearching) return;
            final match = result?.topMatch;
            if (match != null && (result!.isUnique || res.isFinal)) {
              await stopVoiceSearch();
              onMatchFound(match);
              return;
            }
          }
          if (res.isFinal && _isSearching) {
            await stopVoiceSearch();
            onError('no_match');
          }
        },
        onError: (Object err) async {
          if (!_isSearching) return;
          await stopVoiceSearch();
          onError(err.toString());
        },
      );
    } catch (e) {
      await stopVoiceSearch();
      onError(e.toString());
    }
  }

  Future<void> stopVoiceSearch() async {
    _isSearching = false;
    await _decodeSub?.cancel();
    _decodeSub = null;

    try {
      if (_recorder != null) {
        await _recorder!.stop();
      } else if (_session != null) {
        await _session!.cancel();
      }
    } catch (_) {}

    _recorder = null;
    _session = null;
  }
}
