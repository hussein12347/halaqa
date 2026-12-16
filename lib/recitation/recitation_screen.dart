// The recitation screen: choose an ayah, hear what the model heard while the learner recites,
// and after the take show the feedback of the documented engine (lib/feedback/engine.dart).
//
// The SDK hears and reports what it heard. The app's own feedback runs once the take has ended
// (`session.finish()`), on the whole take, with the loaded model's calibration and its
// reference units; it never judges while a take runs and shows only what was heard when the
// calibration or the reference is missing.
import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show compute, debugPrint, kDebugMode;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:quranlab_tajweedformer/quranlab_tajweedformer.dart';

import '../feedback/engine.dart';
import '../feedback/reference_table.dart';
import '../feedback/take_feedback.dart';

/// The five heads the engine reads over the whole take.
const List<String> _engineHeads = [
  'log_probs',
  'inter1_log_probs',
  'timing_log_probs',
  'attr_qalqalah',
  'gem',
];

const String _feedbackDisclaimer =
    'Automatic tajweed feedback can be wrong. It does not replace a qualified teacher.';

/// Converts one SDK head of a finished take to the engine's double-precision head.
EngineHead? _toEngineHead(TajweedHead? head) {
  if (head == null) return null;
  final values = Float64List(head.values.length);
  for (var i = 0; i < values.length; i++) {
    values[i] = head.values[i];
  }
  return EngineHead(frames: head.frames, classes: head.classes, values: values);
}

/// Builds the engine request for one finished take, or null when the take lacks a head the
/// engine reads or the model has no calibration.
EngineRequest? buildEngineRequest({
  required TajweedHeads heads,
  required TajweedModel model,
  required AyahReference ayah,
  required List<int> units,
}) {
  final calibration = model.calibration;
  if (calibration == null) return null;
  final logProbs = _toEngineHead(heads['log_probs']);
  final inter1 = _toEngineHead(heads['inter1_log_probs']);
  final timing = _toEngineHead(heads['timing_log_probs']);
  final attrQalqalah = _toEngineHead(heads['attr_qalqalah']);
  final gem = _toEngineHead(heads['gem']);
  if (logProbs == null || inter1 == null || timing == null || attrQalqalah == null || gem == null) {
    return null;
  }
  return EngineRequest(
    heads: EngineHeads(
      logProbs: logProbs,
      inter1LogProbs: inter1,
      timingLogProbs: timing,
      attrQalqalah: attrQalqalah,
      gem: gem,
    ),
    // The thresholds and weights come only from the loaded model's calibration.
    calibrationJson: calibration.json,
    // The session options name this same context (`model.defaultContext`).
    context: model.defaultContext,
    units: units,
    // Lengthening and shadda entries come from the dataset join table, per ayah.
    lengthening: [
      for (final e in ayah.madd) MaddInput(unit: e.unit, maddClass: e.maddClass, scoring: e.scoring),
    ],
    geminate: [for (final e in ayah.geminate) e.unit],
    sitePreset: 'strict',
    wordPreset: 'strict',
    chosen: const <String>{},
    tokenNames: model.tokens.names,
  );
}

class RecitationScreen extends StatefulWidget {
  const RecitationScreen({super.key});

  @override
  State<RecitationScreen> createState() => _RecitationScreenState();
}

class _RecitationScreenState extends State<RecitationScreen> {
  static const String _key = String.fromEnvironment('QURANLAB_KEY');
  static final bool _debugAutoSample = kDebugMode && const bool.fromEnvironment('QURANLAB_SAMPLE');

  final Future<ReferenceTable> _tableFuture = _loadTable();

  ReferenceTable? _table;
  TajweedClient? _client;
  TajweedModel? _model;
  TajweedSession? _session;
  StreamSubscription<TajweedChunk>? _chunkSub;
  StreamSubscription<TajweedEvent>? _eventSub;

  int _surah = 1;
  int _ayah = 1;
  bool _modelLoading = false;
  double? _modelProgress;
  bool _taking = false;
  bool _finishing = false;
  bool _judging = false;
  bool _autoDebugSample = false;
  String? _autoSampleHeardText;
  int? _takeSurah;
  int? _takeAyah;

  List<String> _heardTokens = const <String>[];
  int _settled = 0;
  TakeFeedbackView? _feedback;
  String? _feedbackNote;

  String? _errorTitle;
  String? _errorMessage;
  String? _errorFix;
  String? _errorDocs;

  static Future<ReferenceTable> _loadTable() async {
    final source = await rootBundle.loadString('assets/reference_table.json');
    return ReferenceTable.parse(source);
  }

  @override
  void initState() {
    super.initState();
    unawaited(_start());
  }

  Future<void> _start() async {
    unawaited(
      _tableFuture.then((table) {
        if (!mounted) return;
        setState(() {
          _table = table;
          _clampSelection();
        });
      }).catchError((Object error) {
        if (!mounted) return;
        setState(() {
          _setError('The ayah table could not be loaded', '$error', null, null);
        });
      }),
    );

    if (_key.isEmpty) return;
    try {
      final client = await TajweedClient.create(_key);
      if (!mounted) return;
      setState(() => _client = client);
      // Download the model ahead of first use, at first launch rather than at the first recitation.
      unawaited(
        client.prefetch().then<void>(
          (_) {},
          onError: (Object error) => debugPrint('QuranLab prefetch: $error'),
        ),
      );
      if (_debugAutoSample) {
        unawaited(_playSample(autoDebug: true));
      }
    } on TajweedError catch (e) {
      if (!mounted) return;
      setState(() => _setErrorFrom(e));
    } catch (e) {
      if (!mounted) return;
      setState(() => _setError('The SDK could not start', '$e', null, null));
    }
  }

  @override
  void dispose() {
    unawaited(_chunkSub?.cancel());
    unawaited(_eventSub?.cancel());
    final session = _session;
    if (session != null) {
      unawaited(session.cancel().then<void>((_) {}, onError: (Object _) {}));
    }
    super.dispose();
  }

  void _clampSelection() {
    final table = _table;
    if (table == null) return;
    final surahs = table.surahNumbers;
    if (surahs.isEmpty) return;
    if (!surahs.contains(_surah)) _surah = surahs.first;
    final ayahs = table.ayahsOf(_surah);
    if (!ayahs.contains(_ayah)) _ayah = ayahs.isEmpty ? 1 : ayahs.first;
  }

  void _clearError() {
    _errorTitle = null;
    _errorMessage = null;
    _errorFix = null;
    _errorDocs = null;
  }

  void _setError(String title, String? message, String? fix, String? docs) {
    _errorTitle = title;
    _errorMessage = message;
    _errorFix = fix;
    _errorDocs = docs;
  }

  void _setErrorFrom(TajweedError e) {
    _setError('The SDK reported ${e.code}', e.message, e.fix.isEmpty ? null : e.fix, e.docs);
  }

  void _clearFeedback() {
    _feedback = null;
    _feedbackNote = null;
    _judging = false;
  }

  void _selectSurah(int surah) {
    final table = _table;
    setState(() {
      _surah = surah;
      final ayahs = table?.ayahsOf(surah) ?? const <int>[];
      if (ayahs.isNotEmpty) _ayah = ayahs.first;
      _clearFeedback();
    });
  }

  void _selectAyah(int ayah) {
    setState(() {
      _ayah = ayah;
      _clearFeedback();
    });
  }

  Future<TajweedModel?> _ensureModel() async {
    final existing = _model;
    if (existing != null) return existing;
    final client = _client;
    if (client == null || _modelLoading) return null;
    setState(() {
      _modelLoading = true;
      _modelProgress = 0;
      _clearError();
    });
    try {
      final model = await client.model(
        onProgress: (done, total) {
          if (!mounted) return;
          setState(() => _modelProgress = total > 0 ? done / total : null);
        },
      );
      if (!mounted) return model;
      setState(() {
        _model = model;
        _modelLoading = false;
        _modelProgress = null;
      });
      return model;
    } on TajweedError catch (e) {
      if (mounted) {
        setState(() {
          _modelLoading = false;
          _modelProgress = null;
          _setErrorFrom(e);
        });
      }
      return null;
    } catch (e) {
      if (mounted) {
        setState(() {
          _modelLoading = false;
          _modelProgress = null;
          _setError('The model could not be loaded', '$e', null, null);
        });
      }
      return null;
    }
  }

  Future<void> _recite() async {
    if (_taking || _modelLoading || _finishing) return;
    final model = await _ensureModel();
    if (model == null || !mounted) return;
    final surah = _surah;
    final ayah = _ayah;
    try {
      final session = await model.listen(
        options: TajweedSessionOptions(
          context: model.defaultContext,
          heads: _engineHeads,
          endOnSilenceMs: 1500,
        ),
      );
      if (!mounted) {
        unawaited(session.cancel().then<void>((_) {}, onError: (Object _) {}));
        return;
      }
      _attachSession(session, surah: surah, ayah: ayah);
    } on TajweedError catch (e) {
      if (!mounted) return;
      setState(() {
        _clearError();
        _setErrorFrom(e);
      });
    }
  }

  Future<void> _playSample({bool autoDebug = false}) async {
    if (_taking || _modelLoading || _finishing) return;
    final model = await _ensureModel();
    if (model == null || !mounted) return;
    if (model.sampleClips.isEmpty) {
      setState(() => _setError('No sample clips', 'This model build ships no sample clips.', null, null));
      return;
    }
    final clip = model.sampleClips.first;
    final parsed = _parseClipAyah(clip.name);
    int? takeSurah;
    int? takeAyah;
    if (parsed != null && mounted) {
      final table = _table;
      final known = table == null || table.ayah(parsed.$1, parsed.$2) != null;
      if (known) {
        takeSurah = parsed.$1;
        takeAyah = parsed.$2;
        setState(() {
          _surah = parsed.$1;
          _ayah = parsed.$2;
        });
      }
    }
    try {
      final session = await model.listenFrom(
        clip,
        options: TajweedSessionOptions(
          context: model.defaultContext,
          heads: _engineHeads,
          backend: TajweedSessionBackend.cpu,
          pace: TajweedPace.fast,
          endOnSilenceMs: 1500,
        ),
      );
      if (!mounted) {
        unawaited(session.cancel().then<void>((_) {}, onError: (Object _) {}));
        return;
      }
      _attachSession(session, surah: takeSurah, ayah: takeAyah, autoDebug: autoDebug);
    } on TajweedError catch (e) {
      if (!mounted) return;
      setState(() {
        _clearError();
        _setErrorFrom(e);
      });
    }
  }

  /// Sample clip names end with the surah and ayah, e.g. `Husary_112001` is 112:1.
  static (int, int)? _parseClipAyah(String name) {
    final match = RegExp(r'_(\d{3})(\d{3})$').firstMatch(name);
    if (match == null) return null;
    final surah = int.tryParse(match.group(1)!);
    final ayah = int.tryParse(match.group(2)!);
    if (surah == null || ayah == null) return null;
    if (surah < 1 || surah > 114 || ayah < 1) return null;
    return (surah, ayah);
  }

  void _attachSession(TajweedSession session, {int? surah, int? ayah, bool autoDebug = false}) {
    _chunkSub?.cancel();
    _eventSub?.cancel();

    setState(() {
      _session = session;
      _taking = true;
      _finishing = false;
      _autoDebugSample = autoDebug;
      _autoSampleHeardText = null;
      _takeSurah = surah;
      _takeAyah = ayah;
      _heardTokens = const <String>[];
      _settled = 0;
      _clearFeedback();
      _clearError();
    });

    _chunkSub = session.chunks.listen(
      _onChunk,
      onError: _onSessionError,
      onDone: () {
        if (_session == session && !_finishing) unawaited(_finishTake());
      },
    );
    _eventSub = session.events.listen(
      (event) {
        if (event is TajweedEnded && mounted) {
          debugPrint('QuranLab take ended: ${event.reason.name}');
        }
      },
      onError: _onSessionError,
    );
  }

  void _onChunk(TajweedChunk chunk) {
    if (!mounted || !_taking) return;
    final decoded = chunk.decoded;
    if (_autoDebugSample) _autoSampleHeardText = decoded.text;
    setState(() {
      _heardTokens = [for (final t in decoded.tokens) t.name];
      _settled = decoded.isFinal ? decoded.tokens.length : decoded.settled;
    });
  }

  void _onSessionError(Object error, StackTrace stack) {
    final session = _session;
    _session = null;
    _taking = false;
    _finishing = false;
    _autoDebugSample = false;
    unawaited(_chunkSub?.cancel());
    unawaited(_eventSub?.cancel());
    _chunkSub = null;
    _eventSub = null;
    if (session != null) {
      unawaited(session.cancel().then<void>((_) {}, onError: (Object _) {}));
    }
    if (!mounted) return;
    setState(() {
      _clearError();
      if (error is TajweedError) {
        _setErrorFrom(error);
      } else {
        _setError('The take failed', '$error', null, null);
      }
    });
  }

  Future<void> _finishTake() async {
    final session = _session;
    if (session == null || _finishing) return;
    _finishing = true;
    if (mounted) setState(() {});
    TajweedHeads? heads;
    try {
      heads = await session.finish();
    } on TajweedError catch (e) {
      if (e.code != TajweedErrorCode.cancelled && mounted) {
        setState(() {
          _clearError();
          _setErrorFrom(e);
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _clearError();
          _setError('The take could not finish', '$e', null, null);
        });
      }
    }

    await _chunkSub?.cancel();
    await _eventSub?.cancel();
    _chunkSub = null;
    _eventSub = null;

    final takeSurah = _takeSurah;
    final takeAyah = _takeAyah;
    final wasAutoSample = _autoDebugSample;
    final autoHeardText = _autoSampleHeardText;
    if (!mounted) return;
    setState(() {
      _session = null;
      _taking = false;
      _finishing = false;
      _autoDebugSample = false;
      _takeSurah = null;
      _takeAyah = null;
      if (heads != null) {
        final decoded = heads.decoded();
        _heardTokens = [for (final t in decoded.tokens) t.name];
        _settled = decoded.tokens.length;
      }
    });

    if (heads != null) {
      if (wasAutoSample && kDebugMode) {
        // The final chunk's `decoded.text`: the whole take as the model heard it.
        debugPrint('QURANLAB_SAMPLE heard: ${autoHeardText ?? heads.decoded().text}');
        try {
          final diagnosis = await _client?.diagnose();
          if (diagnosis != null) debugPrint('QURANLAB_SAMPLE diagnose: ${jsonEncode(diagnosis.json)}');
        } catch (e) {
          debugPrint('QURANLAB_SAMPLE diagnose failed: $e');
        }
      }
      await _judgeAndReport(session: session, heads: heads, surah: takeSurah, ayah: takeAyah);
    }
  }

  Future<void> _judgeAndReport({
    required TajweedSession session,
    required TajweedHeads heads,
    required int? surah,
    required int? ayah,
  }) async {
    final model = _model;
    if (mounted) {
      setState(() {
        _judging = true;
        _feedback = null;
        _feedbackNote = null;
      });
    }

    ReferenceTable? table = _table;
    if (table == null) {
      try {
        table = await _tableFuture;
        if (mounted) setState(() => _table = table);
      } catch (_) {
        table = null;
      }
    }

    TakeFeedbackView? view;
    String? note;
    if (model == null) {
      note = 'The model is not open, so only what was heard is shown; nothing is judged.';
    } else if (model.calibration == null) {
      note = 'This model build ships no calibration, so only what was heard is shown; nothing is judged.';
    } else if (table == null) {
      note = 'The ayah table could not be loaded, so only what was heard is shown; nothing is judged.';
    } else if (surah == null || ayah == null) {
      note = 'The ayah of this take is not known, so only what was heard is shown; nothing is judged.';
    } else {
      final ayahRef = table.ayah(surah, ayah);
      final reference = model.reference;
      if (ayahRef == null) {
        note = 'This ayah has no reference entry, so only what was heard is shown; nothing is judged.';
      } else if (reference == null) {
        note = 'This model build ships no reference data, so only what was heard is shown; nothing is judged.';
      } else {
        try {
          if (!await reference.isDownloaded()) {
            await reference.fetch();
          }
          final ayahUnits = await reference.units(surah, ayah);
          final request = buildEngineRequest(
            heads: heads,
            model: model,
            ayah: ayahRef,
            units: ayahUnits.units,
          );
          if (request == null) {
            note = 'The take did not carry every head the engine reads, so only what was heard is shown.';
          } else {
            // The engine runs once, on the whole finished take, off the UI isolate.
            final result = await compute(evaluateTake, request);
            view = TakeFeedbackView.from(
              result: result,
              table: table,
              surah: surah,
              ayah: ayah,
              tokenNames: model.tokens.names,
              sitePreset: 'strict',
              lengthPreset: 'strict',
              wordPreset: 'strict',
            );
          }
        } on TajweedError catch (e) {
          note = 'The reference data could not be loaded (${e.message}), so only what was heard is shown.';
        } catch (e) {
          debugPrint('Feedback engine: $e');
          note = 'The automatic check could not run on this take, so only what was heard is shown.';
        }
      }
    }

    // The app knows the ayah the learner chose, so it reports the range at the end of
    // every take; the SDK then runs no ayah search of its own for this take.
    if (surah != null && ayah != null) {
      try {
        await session.reportRecited(surah: surah, ayahFrom: ayah, ayahTo: ayah);
      } on TajweedError catch (e) {
        debugPrint('reportRecited: ${e.code} ${e.message}');
      }
    }

    if (!mounted) return;
    setState(() {
      _judging = false;
      _feedback = view;
      _feedbackNote = note;
    });
  }

  Future<void> _openSharingSettings() async {
    final client = _client;
    if (client == null) return;
    try {
      await client.sharing.openSettings();
    } on TajweedError catch (e) {
      if (!mounted) return;
      setState(() {
        _clearError();
        _setErrorFrom(e);
      });
    }
  }

  Future<void> _showDiagnose() async {
    final client = _client;
    if (client == null) return;
    try {
      final diagnosis = await client.diagnose();
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Diagnostics'),
          content: SingleChildScrollView(
            child: SelectableText(const JsonEncoder.withIndent('  ').convert(diagnosis.json)),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(dialogContext).pop(), child: const Text('Close')),
          ],
        ),
      );
    } on TajweedError catch (e) {
      if (!mounted) return;
      setState(() {
        _clearError();
        _setErrorFrom(e);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final table = _table;
    final model = _model;
    final surahs = table?.surahNumbers ?? const <int>[];
    final ayahs = table?.ayahsOf(_surah) ?? const <int>[];
    final ayahRef = table?.ayah(_surah, _ayah);
    final busy = _taking || _finishing;
    final ready = _client != null && !_modelLoading;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Halaqa'),
        actions: [
          IconButton(
            tooltip: 'Sharing settings',
            icon: const Icon(Icons.share_outlined),
            onPressed: _client == null ? null : _openSharingSettings,
          ),
          IconButton(
            tooltip: 'Diagnostics',
            icon: const Icon(Icons.info_outline),
            onPressed: _client == null ? null : _showDiagnose,
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_key.isEmpty)
                    _MessageCard(
                      icon: Icons.key_off_outlined,
                      title: 'App key missing',
                      lines: const [
                        'Pass the key at build time with --dart-define-from-file=quranlab.json.',
                      ],
                      color: scheme.errorContainer,
                      onColor: scheme.onErrorContainer,
                    ),
                  if (_errorTitle != null)
                    _MessageCard(
                      icon: Icons.error_outline,
                      title: _errorTitle!,
                      lines: [
                        ?_errorMessage,
                        ?_errorFix,
                        ?_errorDocs,
                      ],
                      color: scheme.errorContainer,
                      onColor: scheme.onErrorContainer,
                    ),
                  _SectionCard(
                    title: 'Ayah to recite',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: _NumberDropdown(
                                label: 'Surah',
                                value: surahs.contains(_surah) ? _surah : null,
                                values: surahs,
                                enabled: !busy && table != null,
                                onChanged: (v) {
                                  if (v != null) _selectSurah(v);
                                },
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _NumberDropdown(
                                label: 'Ayah',
                                value: ayahs.contains(_ayah) ? _ayah : null,
                                values: ayahs,
                                enabled: !busy && table != null,
                                onChanged: (v) {
                                  if (v != null) _selectAyah(v);
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        if (ayahRef != null)
                          Directionality(
                            textDirection: TextDirection.rtl,
                            child: SelectableText(
                              ayahRef.text,
                              textAlign: TextAlign.right,
                              style: theme.textTheme.headlineSmall?.copyWith(
                                height: 1.9,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          )
                        else
                          Text(
                            table == null ? 'Loading ayah text…' : 'This ayah is not in the reference table.',
                            style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                          ),
                      ],
                    ),
                  ),
                  _SectionCard(
                    title: 'Recite',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (model != null)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Text(
                              'Model ${model.version} is ready on this device.',
                              style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                            ),
                          ),
                        if (_modelLoading) ...[
                          const SizedBox(height: 4),
                          LinearProgressIndicator(value: _modelProgress),
                          const SizedBox(height: 8),
                          Text(
                            _modelProgress == null
                                ? 'Preparing the model…'
                                : 'Getting the model ready… ${(_modelProgress! * 100).round()}%',
                            style: theme.textTheme.bodySmall,
                          ),
                          const SizedBox(height: 12),
                        ],
                        Wrap(
                          spacing: 12,
                          runSpacing: 8,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            FilledButton.icon(
                              onPressed: ready && !busy && _key.isNotEmpty ? _recite : null,
                              icon: const Icon(Icons.mic_none),
                              label: const Text('Recite'),
                            ),
                            if (busy)
                              FilledButton.tonalIcon(
                                onPressed: _finishing ? null : _finishTake,
                                icon: const Icon(Icons.stop_circle_outlined),
                                label: const Text('Stop'),
                              ),
                            if (kDebugMode)
                              OutlinedButton.icon(
                                onPressed: ready && !busy && _key.isNotEmpty ? _playSample : null,
                                icon: const Icon(Icons.play_arrow),
                                label: const Text('Play sample clip'),
                              ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'The microphone listens while you recite the chosen ayah. The model runs on this device.',
                          style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                  _SectionCard(
                    title: 'What the model heard',
                    child: _heardTokens.isEmpty
                        ? Text(
                            busy ? 'Listening…' : 'Nothing heard yet. The tokens the model hears appear here while you recite.',
                            style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                          )
                        : HeardTokensView(tokens: _heardTokens, settled: _settled),
                  ),
                  if (_judging)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 16),
                      child: Row(
                        children: [
                          SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)),
                          SizedBox(width: 12),
                          Expanded(child: Text('Checking the finished take with the calibrated engine…')),
                        ],
                      ),
                    ),
                  if (_feedbackNote != null && !_judging)
                    _MessageCard(
                      icon: Icons.info_outline,
                      title: 'What was heard only',
                      lines: [_feedbackNote!],
                      color: scheme.surfaceContainerHighest,
                      onColor: scheme.onSurface,
                    ),
                  if (_feedback != null && !_judging)
                    _SectionCard(
                      title: 'After the take',
                      child: FeedbackReportView(view: _feedback!, tokenNames: model?.tokens.names ?? defaultTokenNames),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The tokens the model heard: settled leading tokens at full strength, the still-changing tail
/// dimmed. Word bars (`|`) become gaps.
class HeardTokensView extends StatelessWidget {
  const HeardTokensView({super.key, required this.tokens, required this.settled});

  final List<String> tokens;
  final int settled;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Semantics(
        label: 'What the model heard',
        child: Wrap(
          spacing: 6,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            for (var i = 0; i < tokens.length; i++)
              if (tokens[i] == '|')
                const SizedBox(width: 18, height: 6)
              else
                Opacity(
                  key: ValueKey('heard-token-$i'),
                  opacity: i < settled ? 1.0 : 0.35,
                  child: Text(
                    tokens[i],
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: i < settled ? FontWeight.w600 : FontWeight.w400,
                      color: i < settled ? scheme.onSurface : scheme.onSurfaceVariant,
                    ),
                  ),
                ),
          ],
        ),
      ),
    );
  }
}

/// The feedback of one finished take: what the engine flagged, what was heard against what the
/// ayah has, and where the books state a lengthening (or qalqalah / shadda) rule.
class FeedbackReportView extends StatelessWidget {
  const FeedbackReportView({super.key, required this.view, required this.tokenNames});

  final TakeFeedbackView view;
  final List<String> tokenNames;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final headingStyle = theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600);
    final bodyStyle = theme.textTheme.bodyMedium?.copyWith(height: 1.45);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerHighest.withValues(alpha: 0.6),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(_feedbackDisclaimer, style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
        ),
        if (view.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text('No places were flagged by the automatic check.', style: bodyStyle),
          ),
        if (view.sites.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text('Places flagged for another look', style: headingStyle),
          const SizedBox(height: 4),
          for (final f in view.sites)
            _FlagCard(
              title: 'Word ${f.wordNumber} · ${describeSiteClass(f.siteClass)}',
              body: 'The model heard "${f.heard(tokenNames)}" where the ayah has "${f.expected(tokenNames)}".',
            ),
        ],
        if (view.madd.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text('Lengthening (madd)', style: headingStyle),
          for (final f in view.madd)
            _FlagCard(
              title: 'A long vowel was counted differently',
              body: 'The model counted ${f.heardCount ?? '—'} counts here; this place is read with '
                  '${f.acceptedCounts.join(', ')} counts.',
              child: f.rule == null ? null : CitationBlock(rule: f.rule),
            ),
        ],
        if (view.flaggedWords.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text('Per-word check', style: headingStyle),
          const SizedBox(height: 4),
          for (final w in view.flaggedWords)
            _FlagCard(
              title: 'Word ${w.word + 1}',
              body: 'The per-word readout flagged this word: ${describeSiteClass(w.className)}.',
            ),
        ],
      ],
    );
  }
}

class _FlagCard extends StatelessWidget {
  const _FlagCard({required this.title, required this.body, this.child});

  final String title;
  final String body;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: scheme.surface,
        border: Border.all(color: scheme.outlineVariant),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          Text(body, style: theme.textTheme.bodyMedium?.copyWith(height: 1.4)),
          ?child,
        ],
      ),
    );
  }
}

/// Where the classical books state the rule, from the table's first acceptable citation row
/// (never another row, never translated or shortened), with its status in words.
class CitationBlock extends StatelessWidget {
  const CitationBlock({super.key, required this.rule});

  final RuleEntry? rule;

  @override
  Widget build(BuildContext context) {
    final entry = rule;
    if (entry == null) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final row = entry.row;
    final statusText = row == null ? null : citationStatusWords(row.statusCode);
    final usableRow = statusText == null ? null : row;

    Widget body(String text, {TextDirection? direction}) => Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Text(
            text,
            textDirection: direction,
            textAlign: direction == TextDirection.rtl ? TextAlign.right : TextAlign.left,
            style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant, height: 1.4),
          ),
        );

    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Where the books state this rule', style: theme.textTheme.labelLarge),
          if (entry.nameAr != null && entry.nameAr!.isNotEmpty)
            body(entry.nameAr!, direction: TextDirection.rtl),
          if (entry.nameEn != null && entry.nameEn!.isNotEmpty) body(entry.nameEn!),
          if (usableRow != null) ...[
            if (usableRow.cited != null && usableRow.cited!.isNotEmpty)
              body(usableRow.cited!, direction: TextDirection.rtl),
            if (usableRow.work != null && usableRow.work!.isNotEmpty) body(usableRow.work!),
            if (usableRow.workAr != null && usableRow.workAr!.isNotEmpty)
              body(usableRow.workAr!, direction: TextDirection.rtl),
            if (usableRow.author != null && usableRow.author!.isNotEmpty) body(usableRow.author!),
            if (usableRow.edition != null && usableRow.edition!.isNotEmpty) body(usableRow.edition!),
            if (usableRow.volume != null || usableRow.page != null)
              body([
                if (usableRow.volume != null) 'Volume ${usableRow.volume}',
                if (usableRow.page != null) 'Page ${usableRow.page}',
              ].join(', ')),
            if (usableRow.bayt != null && usableRow.bayt!.isNotEmpty) body('Bayt ${usableRow.bayt}'),
            body(statusText!),
            if (usableRow.excerpt != null && usableRow.excerpt!.isNotEmpty)
              body(usableRow.excerpt!, direction: TextDirection.rtl),
            if (usableRow.url != null && usableRow.url!.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: SelectableText(
                  usableRow.url!,
                  style: theme.textTheme.bodySmall?.copyWith(color: scheme.primary),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(height: 10),
            child,
          ],
        ),
      ),
    );
  }
}

class _MessageCard extends StatelessWidget {
  const _MessageCard({
    required this.icon,
    required this.title,
    required this.lines,
    required this.color,
    required this.onColor,
  });

  final IconData icon;
  final String title;
  final List<String> lines;
  final Color color;
  final Color onColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(12)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: onColor),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: theme.textTheme.titleSmall?.copyWith(color: onColor, fontWeight: FontWeight.w600)),
                for (final line in lines)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: SelectableText(line, style: theme.textTheme.bodySmall?.copyWith(color: onColor, height: 1.4)),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NumberDropdown extends StatelessWidget {
  const _NumberDropdown({
    required this.label,
    required this.value,
    required this.values,
    required this.enabled,
    required this.onChanged,
  });

  final String label;
  final int? value;
  final List<int> values;
  final bool enabled;
  final ValueChanged<int?> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InputDecorator(
      decoration: InputDecoration(
        labelText: label,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<int>(
          value: value,
          isExpanded: true,
          hint: Text(label, style: theme.textTheme.bodyMedium),
          items: [
            for (final n in values)
              DropdownMenuItem<int>(value: n, child: Text('$n')),
          ],
          onChanged: enabled ? onChanged : null,
        ),
      ),
    );
  }
}
