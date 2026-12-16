// Feedback engine for Hafs 'an 'Asim, built on the calibrated check documented at
// https://sdk.quranlab.ai/skills/quranlab-sdk/ref/engine.md (the published engine page and its vectors).
//
// This is the app's own judge over the model's output: it reads the take's heads after the take has
// ended and compares them with the expected units of the ayah. It never judges a recitation while it
// runs, and its wording never sounds like a religious ruling. Every threshold, weight and set is read
// from the loaded model's calibration (model.calibration), never written in code.
import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

/// Token names of the 38-token TajweedFormer V4 vocabulary, used for labels when a request does not
/// supply the loaded model's own [EngineRequest.tokenNames].
const List<String> defaultTokenNames = [
  '', '|', //
  'ء', 'ب', 'ت', 'ث', 'ج', 'ح', 'خ', 'د', 'ذ', 'ر', 'ز', 'س', 'ش', 'ص', 'ض', 'ط', 'ظ', 'ع', 'غ', 'ف', 'ق', 'ك', 'ل', 'م', 'ن', 'ه', 'و', 'ي', //
  'n', 'a', 'i', 'u', 'aa', 'ii', 'uu', '?', //
];

/// A head's values: [frames] rows of [classes] float values, row major.
class EngineHead {
  EngineHead({required this.frames, required this.classes, required Float64List values})
      : values = values.length == frames * classes
            ? values
            : (throw ArgumentError('head values: ${values.length} for $frames x $classes'));

  factory EngineHead.fromRows(List<List<double>> rows) {
    final frames = rows.length;
    final classes = frames == 0 ? 0 : rows.first.length;
    final out = Float64List(frames * classes);
    for (var t = 0; t < frames; t++) {
      for (var c = 0; c < classes; c++) {
        out[t * classes + c] = rows[t][c];
      }
    }
    return EngineHead(frames: frames, classes: classes, values: out);
  }

  factory EngineHead.fromFloat32Base64(int frames, int classes, String base64) {
    final bytes = base64Decode(base64);
    final data = ByteData.sublistView(bytes);
    final out = Float64List(frames * classes);
    for (var i = 0; i < out.length; i++) {
      out[i] = data.getFloat32(i * 4, Endian.little);
    }
    return EngineHead(frames: frames, classes: classes, values: out);
  }

  final int frames;
  final int classes;
  final Float64List values;

  double at(int frame, int cls) => values[frame * classes + cls];
}

/// The five heads the engine reads, by name (`log_probs`, `inter1_log_probs`, `timing_log_probs`,
/// `attr_qalqalah`, `gem`).
class EngineHeads {
  const EngineHeads({
    required this.logProbs,
    required this.inter1LogProbs,
    required this.timingLogProbs,
    required this.attrQalqalah,
    required this.gem,
  });

  final EngineHead logProbs;
  final EngineHead inter1LogProbs;
  final EngineHead timingLogProbs;
  final EngineHead attrQalqalah;
  final EngineHead gem;
}

/// One lengthening entry of the expected ayah: the long vowel's index in the units without word
/// bars, its class (`fixed2`, `muttasil`, `free`, `lazim`) and the counts its scoring accepts.
class MaddInput {
  const MaddInput({required this.unit, required this.maddClass, required this.scoring});

  final int unit;
  final String maddClass;
  final List<int> scoring;
}

/// Everything the engine reads for one finished take.
class EngineRequest {
  const EngineRequest({
    required this.heads,
    required this.calibrationJson,
    required this.context,
    required this.units,
    required this.lengthening,
    required this.geminate,
    this.sitePreset = 'strict',
    this.wordPreset = 'strict',
    this.chosen = const <String>{},
    this.tokenNames = defaultTokenNames,
  });

  final EngineHeads heads;

  /// `model.calibration.json` (with any calibration changes already applied).
  final String calibrationJson;

  /// The context the take ran in (`model.calibration` at this context).
  final String context;

  /// The ayah's expected units, with word bars (id 1) between words, as `model.reference.units`
  /// gives them.
  final List<int> units;

  /// The ayah's lengthening entries from the dataset join.
  final List<MaddInput> lengthening;

  /// The ayah's geminate consonant indices (in the units without word bars), from the dataset join.
  final List<int> geminate;

  /// The set for site checks: `strict` unless the developer chose another.
  final String sitePreset;

  /// The set for the per-word readout: `strict` unless the developer chose another.
  final String wordPreset;

  /// Checks chosen beyond `validated` (`experimental` or `unverified` checks the screen shows).
  final Set<String> chosen;

  /// Token names for labels; the defaults are the V4 vocabulary's.
  final List<String> tokenNames;
}

/// One site's best alternative for a class.
class SiteClassScore {
  const SiteClassScore({
    required this.alternative,
    required this.label,
    required this.llrLogProbs,
    required this.llrInter1,
    required this.fused,
  });

  final List<int> alternative;
  final String label;

  /// The log-likelihood ratio on `log_probs`, clipped to [-30, 30] for display/comparison.
  final double llrLogProbs;

  /// The log-likelihood ratio on `inter1_log_probs`, clipped to [-30, 30] for display/comparison.
  final double llrInter1;

  /// The fused, clipped value the flag is decided on.
  final double fused;
}

/// The flags of one site at one set.
class SiteFlags {
  const SiteFlags({required this.classes, required this.siteClass});

  final List<String> classes;
  final String? siteClass;
}

/// A site (a consonant of the expected units, with the vowel after it when one follows).
class EngineSite {
  const EngineSite({
    required this.i,
    required this.window,
    required this.word,
    required this.classes,
    required this.flagged,
  });

  final int i;
  final List<int> window;
  final int word;
  final Map<String, SiteClassScore> classes;
  final Map<String, SiteFlags> flagged;
}

/// One word's per-word readout.
class EngineWordScore {
  const EngineWordScore({
    required this.word,
    required this.fused,
    required this.label,
    required this.className,
    required this.flagged,
  });

  final int word;
  final double fused;
  final String label;
  final String className;
  final Map<String, bool> flagged;
}

class MaddItem {
  const MaddItem({
    required this.i,
    required this.maddClass,
    required this.scoring,
    required this.aaredAtStop,
    required this.ratio,
    required this.count,
    required this.flagged,
  });

  final int i;
  final String maddClass;
  final List<int> scoring;
  final bool aaredAtStop;
  final double? ratio;
  final Map<String, int?> count;
  final Map<String, bool> flagged;
}

class EngineMadd {
  const EngineMadd({required this.shortVowelMedianFrames, required this.items});

  final double? shortVowelMedianFrames;
  final List<MaddItem> items;
}

class QalqalahScore {
  const QalqalahScore({required this.i, required this.pBurst, required this.flagged});

  final int i;
  final double? pBurst;
  final Map<String, bool> flagged;
}

class GeminationScore {
  const GeminationScore({required this.i, required this.pHeld, required this.flagged});

  final int i;
  final double? pHeld;
  final Map<String, bool> flagged;
}

/// What the engine gives for one finished take.
class FeedbackResult {
  const FeedbackResult({
    required this.path,
    required this.pathWord,
    required this.sites,
    required this.words,
    required this.spans,
    required this.madd,
    required this.qalqalah,
    required this.gemination,
    required this.siteSets,
    required this.wordSets,
    required this.lengthSets,
  });

  final List<int> path;
  final List<int> pathWord;
  final List<EngineSite> sites;
  final List<EngineWordScore> words;

  /// Per unit of [path]: `[i, firstFrame, frameAfterLast]` in `timing_log_probs` frames.
  final List<List<int>> spans;
  final EngineMadd madd;
  final List<QalqalahScore> qalqalah;
  final List<GeminationScore> gemination;
  final List<String> siteSets;
  final List<String> wordSets;
  final List<String> lengthSets;

  /// The result in the shape of the published engine vectors (for the vector tests and the live check).
  Map<String, Object?> toVectorMap() {
    final mustFlag = <String, List<List<Object>>>{
      for (final set in siteSets)
        set: [
          for (final s in sites)
            if (s.flagged[set]!.siteClass != null) [s.i, s.flagged[set]!.siteClass!],
        ],
    };
    return {
      'path': path,
      'path_word': pathWord,
      'sites': [
        for (final s in sites)
          {
            'i': s.i,
            'window': s.window,
            'word': s.word,
            'classes': {
              for (final e in s.classes.entries)
                e.key: {
                  'alternative': e.value.alternative,
                  'label': e.value.label,
                  'llr_log_probs': e.value.llrLogProbs,
                  'llr_inter1': e.value.llrInter1,
                  'fused': e.value.fused,
                },
            },
            'flagged': {
              for (final set in siteSets)
                set: {
                  'classes': s.flagged[set]!.classes,
                  'site_class': s.flagged[set]!.siteClass,
                },
            },
          },
      ],
      'words': [
        for (final w in words)
          {
            'word': w.word,
            'fused': w.fused,
            'label': w.label,
            'class': w.className,
            'flagged': {for (final set in wordSets) set: w.flagged[set] ?? false},
          },
      ],
      'spans': spans,
      'madd': {
        'short_vowel_median_frames': madd.shortVowelMedianFrames,
        'items': [
          for (final m in madd.items)
            {
              'i': m.i,
              'class': m.maddClass,
              'scoring': m.scoring,
              'aared_at_stop': m.aaredAtStop,
              'ratio': m.ratio,
              'count': {for (final set in lengthSets) set: m.count[set]},
              'flagged': {for (final set in lengthSets) set: m.flagged[set] ?? false},
            },
        ],
      },
      'qalqalah': [
        for (final q in qalqalah)
          {
            'i': q.i,
            'p_burst': q.pBurst,
            'flagged': {for (final set in lengthSets) set: q.flagged[set] ?? false},
          },
      ],
      'gemination': [
        for (final g in gemination)
          {
            'i': g.i,
            'p_held': g.pHeld,
            'flagged': {for (final set in lengthSets) set: g.flagged[set] ?? false},
          },
      ],
      'must_flag': mustFlag,
    };
  }
}

/// Applies the calibration changes of an engine vector case (dot-separated paths) to a copy of the
/// calibration JSON, returning its text.
String applyCalibrationChanges(String calibrationJson, Map<String, Object?> changes) {
  if (changes.isEmpty) return calibrationJson;
  final root = jsonDecode(calibrationJson) as Map<String, dynamic>;
  for (final entry in changes.entries) {
    final keys = entry.key.split('.');
    Map<String, dynamic> node = root;
    for (var i = 0; i < keys.length - 1; i++) {
      final next = node[keys[i]];
      if (next is Map<String, dynamic>) {
        node = next;
      } else if (next is Map) {
        final m = next.cast<String, dynamic>();
        node[keys[i]] = m;
        node = m;
      } else {
        final m = <String, dynamic>{};
        node[keys[i]] = m;
        node = m;
      }
    }
    node[keys.last] = entry.value;
  }
  return jsonEncode(root);
}

/// Runs the calibrated check on a finished take. Pass the whole take's five heads, the loaded
/// calibration, the context the take ran in, and the expected ayah's units and dataset-join entries.
FeedbackResult evaluateTake(EngineRequest request) {
  final engine = _Engine(request);
  return engine.run();
}

// ---------------------------------------------------------------------------------------------------
// Implementation
// ---------------------------------------------------------------------------------------------------

const double _negInf = double.negativeInfinity;
const int _blank = 0;
const int _wordBar = 1;
const int _firstConsonant = 2;
const int _ikhfaNasal = 30;
const int _firstVowel = 31;
const int _lastVowel = 36;

double _logAddExp(double a, double b) {
  if (a == _negInf) return b;
  if (b == _negInf) return a;
  if (a < b) {
    final t = a;
    a = b;
    b = t;
  }
  return a + math.log(1 + math.exp(b - a));
}

class _Alt {
  _Alt(this.window, this.className, this.label);
  final List<int> window;
  final String className;
  final String label;
}

class _Engine {
  _Engine(this.req)
      : path = <int>[],
        pathWord = <int>[],
        tokenNames = req.tokenNames;

  final EngineRequest req;
  final List<int> path;
  final List<int> pathWord;
  final List<String> tokenNames;

  late Map<String, dynamic> cal;
  late Map<String, dynamic> ctx;
  late List<String> calClasses;
  late List<String> siteSets;
  late List<String> lengthSets;
  late List<String> wordSets;
  late double clipLo;
  late double clipHi;
  late Map<String, dynamic> fusionA;
  late List<String> calClassOrder;

  // Prepared head matrices.
  late Float64List _matA;
  late Float64List _matB;
  late int _tA;
  late int _cA;
  late int _tB;
  late int _cB;
  late EngineHead _timing;

  // Caches of full-sequence CTC likelihoods by sequence key.
  final Map<String, double> _llA = {};
  final Map<String, double> _llB = {};
  late double _llPA;
  late double _llPB;

  void _prepare() {
    // Path: units without word bars; word index increments at each bar.
    var word = 0;
    for (var i = 0; i < req.units.length; i++) {
      final u = req.units[i];
      if (u == _wordBar) {
        word++;
      } else {
        path.add(u);
        pathWord.add(word);
      }
    }
    cal = jsonDecode(req.calibrationJson) as Map<String, dynamic>;
    final contexts = cal['contexts'];
    if (contexts is! Map || contexts[req.context] is! Map) {
      throw StateError('calibration has no context ${req.context}');
    }
    ctx = (contexts[req.context] as Map).cast<String, dynamic>();
    final classes = cal['classes'];
    calClassOrder = classes is List ? classes.whereType<String>().toList() : const <String>[];
    calClasses = calClassOrder;
    final presets = cal['presets'];
    siteSets = presets is Map ? presets.keys.whereType<String>().toList() : const ['strict', 'balanced', 'sensitive', 'very_sensitive'];
    lengthSets = const ['strict', 'balanced'];
    final wordBlock = ctx['word'];
    wordSets = wordBlock is Map && wordBlock['presets'] is Map
        ? (wordBlock['presets'] as Map).keys.whereType<String>().toList()
        : const ['strict', 'general', 'beginner'];
    if (!siteSets.contains(req.sitePreset)) {
      throw ArgumentError('site preset ${req.sitePreset} not in calibration');
    }
    final fusion = ctx['fusion'];
    final clip = fusion is Map ? fusion['clip'] : null;
    clipLo = clip is List && clip.length >= 2 ? _toDouble(clip[0]) ?? -30 : -30;
    clipHi = clip is List && clip.length >= 2 ? _toDouble(clip[1]) ?? 30 : 30;
    final a = fusion is Map ? fusion['a'] : null;
    fusionA = a is Map ? a.cast<String, dynamic>() : <String, dynamic>{};

    // Head A: log_probs as it comes. Head B: inter1 with the word bar merged into blank.
    final aHead = req.heads.logProbs;
    _tA = aHead.frames;
    _cA = aHead.classes;
    _matA = Float64List.fromList(aHead.values);
    final bHead = req.heads.inter1LogProbs;
    _tB = bHead.frames;
    _cB = bHead.classes;
    _matB = Float64List.fromList(bHead.values);
    if (_cB > _wordBar) {
      for (var t = 0; t < _tB; t++) {
        final off = t * _cB;
        final merged = _logAddExp(_matB[off + _blank], _matB[off + _wordBar]);
        _matB[off + _blank] = merged;
        _matB[off + _wordBar] = _negInf;
      }
    }
    _timing = req.heads.timingLogProbs;
    _llPA = _ctcCached(true, path);
    _llPB = _ctcCached(false, path);
  }

  double? _toDouble(Object? v) => v is num ? v.toDouble() : null;

  Object? _dig(Object? base, List<Object> keys) {
    Object? v = base;
    for (final k in keys) {
      if (v is Map) {
        v = v[k];
      } else {
        return null;
      }
    }
    return v;
  }

  double? _num(Object? base, List<Object> keys) => _toDouble(_dig(base, keys));

  String? _str(Object? base, List<Object> keys) {
    final v = _dig(base, keys);
    return v is String ? v : null;
  }

  double _fusionWeight(String className) {
    final v = fusionA[className] ?? fusionA['default'];
    return _toDouble(v) ?? 0.5;
  }

  /// `validated` shows by default; `experimental` and `unverified` show only when explicitly chosen;
  /// `off` never shows.
  bool _allows(Object? status, bool chosen) {
    if (status == 'validated') return true;
    if (status == 'experimental' || status == 'unverified') return chosen;
    return false;
  }

  double _ctcCached(bool headA, List<int> labels) {
    final cache = headA ? _llA : _llB;
    final key = labels.join(',');
    final hit = cache[key];
    if (hit != null) return hit;
    final ll = headA
        ? _ctcForward(_matA, _tA, _cA, labels)
        : _ctcForward(_matB, _tB, _cB, labels);
    cache[key] = ll;
    return ll;
  }

  /// Full-sequence CTC forward log-likelihood in log space, exact and in double precision.
  double _ctcForward(Float64List mat, int frames, int classes, List<int> labels) {
    final l = labels.length;
    if (frames == 0) return _negInf;
    if (l == 0) {
      var sum = 0.0;
      for (var t = 0; t < frames; t++) {
        sum += mat[t * classes + _blank];
      }
      return sum;
    }
    final sCount = 2 * l + 1;
    final stateToken = Int32List(sCount);
    for (var s = 0; s < sCount; s++) {
      stateToken[s] = s.isEven ? _blank : labels[s ~/ 2];
    }
    var alpha = Float64List(sCount)..fillRange(0, sCount, _negInf);
    var next = Float64List(sCount);
    alpha[0] = mat[_blank];
    alpha[1] = mat[labels[0]];
    for (var t = 1; t < frames; t++) {
      final off = t * classes;
      for (var s = 0; s < sCount; s++) {
        var v = alpha[s];
        if (s >= 1) v = _logAddExp(v, alpha[s - 1]);
        if (s >= 2 && s.isOdd && stateToken[s] != stateToken[s - 2]) {
          v = _logAddExp(v, alpha[s - 2]);
        }
        next[s] = v == _negInf ? _negInf : v + mat[off + stateToken[s]];
      }
      final tmp = alpha;
      alpha = next;
      next = tmp;
    }
    return _logAddExp(alpha[sCount - 1], alpha[sCount - 2]);
  }

  double _fusedFor(List<int> candidate, String className) {
    final llA = _ctcCached(true, candidate) - _llPA;
    final llB = _ctcCached(false, candidate) - _llPB;
    final a = _fusionWeight(className);
    var f = a * llA + (1 - a) * llB;
    if (f.isNaN) f = -30;
    return _clipFinite(f, clipLo, clipHi);
  }

  double _clipFinite(double x, double lo, double hi) {
    if (x.isNaN) return lo;
    if (x == double.infinity) return hi;
    if (x == _negInf) return lo;
    return x < lo ? lo : (x > hi ? hi : x);
  }

  String _tokenName(int id) => id >= 0 && id < tokenNames.length ? tokenNames[id] : '?';

  /// The alternatives of the documented engine for a window, in the documented order.
  List<_Alt> _alternatives(List<int> window, {required bool wordMode}) {
    final out = <_Alt>[];
    final n = window.length;
    for (var p = 0; p < n; p++) {
      final orig = window[p];
      int groupStart;
      int groupEnd;
      bool isVowel;
      if (orig >= _firstConsonant && orig <= _ikhfaNasal) {
        groupStart = _firstConsonant;
        groupEnd = _ikhfaNasal;
        isVowel = false;
      } else if (orig >= _firstVowel && orig <= _lastVowel) {
        groupStart = _firstVowel;
        groupEnd = _lastVowel;
        isVowel = true;
      } else {
        continue;
      }
      // Substitutions in ascending token id order.
      for (var id = groupStart; id <= groupEnd; id++) {
        if (id == orig) continue;
        final alt = List<int>.of(window);
        alt[p] = id;
        String cls;
        if (!isVowel) {
          cls = 'cons_sub';
        } else if (orig <= 33 && id == orig + 3) {
          cls = 'short_to_long';
        } else if (orig >= 34 && id == orig - 3) {
          cls = 'long_to_short';
        } else {
          cls = 'vowel_sub';
        }
        out.add(_Alt(alt, cls, 'sub$p:${_tokenName(id)}'));
      }
      // Deletion.
      final del = List<int>.of(window)..removeAt(p);
      if (!(wordMode && del.isEmpty)) {
        out.add(_Alt(del, isVowel ? 'vowel_del' : 'cons_del', 'del$p'));
      }
      // Insertion right after a consonant (or ikhfa nasal) that has no vowel after it inside the window.
      if (!isVowel) {
        final hasVowelAfter = p + 1 < n && window[p + 1] >= _firstVowel && window[p + 1] <= _lastVowel;
        if (!hasVowelAfter) {
          for (var id = _firstVowel; id <= _lastVowel; id++) {
            final alt = List<int>.of(window)..insert(p + 1, id);
            out.add(_Alt(alt, 'vowel_ins', 'ins$p:${_tokenName(id)}'));
          }
        }
      }
    }
    return out;
  }

  FeedbackResult run() {
    _prepare();
    final spans = _alignSpans();
    final sites = _siteChecks();
    final words = _wordChecks();
    final madd = _maddChecks(spans);
    final qalqalah = _qalqalahChecks(spans);
    final gemination = _geminationChecks(spans);
    return FeedbackResult(
      path: List.unmodifiable(path),
      pathWord: List.unmodifiable(pathWord),
      sites: sites,
      words: words,
      spans: [for (final s in spans) [s.i, s.first, s.end]],
      madd: madd,
      qalqalah: qalqalah,
      gemination: gemination,
      siteSets: siteSets,
      wordSets: wordSets,
      lengthSets: lengthSets,
    );
  }

  // ---- step 10: Viterbi alignment on timing_log_probs ----

  List<_Span> _alignSpans() {
    final l = path.length;
    if (l == 0) return <_Span>[];
    // States: blank, units of word 0, blank, units of word 1, ..., final blank.
    final tokens = <int>[];
    final unitOf = <int>[];
    final isBlank = <bool>[];
    void addBlank() {
      tokens.add(_blank);
      unitOf.add(-1);
      isBlank.add(true);
    }

    addBlank();
    for (var i = 0; i < l; i++) {
      if (i > 0 && pathWord[i] != pathWord[i - 1]) addBlank();
      tokens.add(path[i]);
      unitOf.add(i);
      isBlank.add(false);
    }
    addBlank();
    final sCount = tokens.length;
    final tCount = _timing.frames;
    if (tCount == 0) {
      return [for (var i = 0; i < l; i++) _Span(i, 0, 0)];
    }
    final values = _timing.values;
    final classes = _timing.classes;
    void frameOff(int t, Float64List dst, int idx, int token) {
      dst[idx] = values[t * classes + token];
    }

    var dp = Float64List(sCount)..fillRange(0, sCount, _negInf);
    var next = Float64List(sCount);
    // Start in the first blank or the first unit.
    frameOff(0, dp, 0, tokens[0]);
    frameOff(0, dp, 1, tokens[1]);
    final back = List<Int8List>.generate(tCount, (_) => Int8List(sCount));
    for (var t = 1; t < tCount; t++) {
      final row = t * classes;
      next.fillRange(0, sCount, _negInf);
      for (var s = 0; s < sCount; s++) {
        var best = dp[s];
        var prev = s; // delta 0: stay
        final fromMove = s >= 1 ? dp[s - 1] : _negInf;
        if (fromMove > best) {
          best = fromMove;
          prev = s - 1; // delta 1: move
        }
        if (s >= 2 && isBlank[s - 1] && !isBlank[s - 2] && !isBlank[s]) {
          final fromJump = dp[s - 2];
          if (fromJump > best) {
            best = fromJump;
            prev = s - 2; // delta 2: jump over a blank
          }
        }
        if (best != _negInf) {
          next[s] = best + values[row + tokens[s]];
          back[t][s] = s - prev;
        }
      }
      final tmp = dp;
      dp = next;
      next = tmp;
    }
    // End in the last blank or the last unit; on a tie the last blank wins.
    var end = dp[sCount - 1] >= dp[sCount - 2] ? sCount - 1 : sCount - 2;
    final stateAt = Int32List(tCount);
    stateAt[tCount - 1] = end;
    for (var t = tCount - 1; t > 0; t--) {
      end -= back[t][end];
      stateAt[t - 1] = end;
    }
    final first = List<int>.filled(l, -1);
    final afterLast = List<int>.filled(l, -1);
    for (var t = 0; t < tCount; t++) {
      final s = stateAt[t];
      if (isBlank[s]) continue;
      final u = unitOf[s];
      if (first[u] < 0) first[u] = t;
      afterLast[u] = t + 1;
    }
    return [for (var i = 0; i < l; i++) _Span(i, first[i] < 0 ? 0 : first[i], afterLast[i] < 0 ? 0 : afterLast[i])];
  }

  // ---- steps 4 to 9: site checks ----

  List<EngineSite> _siteChecks() {
    final out = <EngineSite>[];
    final l = path.length;
    for (var i = 0; i < l; i++) {
      final u = path[i];
      if (u < _firstConsonant || u > 29) continue; // the 28 consonants only (not ikhfa nasal 30)
      List<int> window;
      if (i + 1 < l && path[i + 1] >= _firstVowel && path[i + 1] <= _lastVowel) {
        window = [u, path[i + 1]];
      } else {
        window = [u];
      }
      final alts = _alternatives(window, wordMode: false);
      final bestFused = <String, double>{};
      final best = <String, _Alt>{};
      final bestCandidate = <String, List<int>>{};
      for (final alt in alts) {
        final candidate = <int>[...path.sublist(0, i), ...alt.window, ...path.sublist(i + window.length)];
        final f = _fusedFor(candidate, alt.className);
        final cur = bestFused[alt.className];
        if (cur == null || f > cur) {
          bestFused[alt.className] = f;
          best[alt.className] = alt;
          bestCandidate[alt.className] = candidate;
        }
      }
      // What each class shows: status from the calibration at this context, gated by chosen checks.
      final shows = <String, bool>{
        for (final cls in best.keys)
          cls: _allows(_str(ctx, ['sites', cls, 'status']), req.chosen.contains(cls)),
      };
      final classesOut = <String, SiteClassScore>{};
      for (final cls in best.keys) {
        final alt = best[cls]!;
        final cand = bestCandidate[cls]!;
        final rawA = _ctcCached(true, cand) - _llPA;
        final rawB = _ctcCached(false, cand) - _llPB;
        classesOut[cls] = SiteClassScore(
          alternative: List.unmodifiable(alt.window),
          label: alt.label,
          llrLogProbs: _clipFinite(rawA, -30, 30),
          llrInter1: _clipFinite(rawB, -30, 30),
          fused: bestFused[cls]!,
        );
      }
      final flaggedOut = <String, SiteFlags>{};
      for (final set in siteSets) {
        final flaggedClasses = <String>[];
        for (final cls in calClassOrder) {
          if (!best.containsKey(cls)) continue;
          if (!(shows[cls] ?? false)) continue;
          final threshold = _num(ctx, ['sites', cls, 'thresholds', set]);
          if (threshold == null) continue;
          if (bestFused[cls]! > threshold) flaggedClasses.add(cls);
        }
        String? siteClass;
        var top = _negInf;
        for (final cls in calClassOrder) {
          if (!flaggedClasses.contains(cls)) continue;
          final v = bestFused[cls]!;
          if (siteClass == null || v > top) {
            top = v;
            siteClass = cls;
          }
        }
        flaggedOut[set] = SiteFlags(classes: List.unmodifiable(flaggedClasses), siteClass: siteClass);
      }
      out.add(EngineSite(
        i: i,
        window: List.unmodifiable(window),
        word: pathWord[i],
        classes: Map.unmodifiable(classesOut),
        flagged: Map.unmodifiable(flaggedOut),
      ));
    }
    return out;
  }

  // ---- step 14: per-word readout ----

  List<EngineWordScore> _wordChecks() {
    final wordBlock = ctx['word'];
    if (wordBlock is! Map) return const [];
    final out = <EngineWordScore>[];
    final l = path.length;
    var start = 0;
    while (start < l) {
      final w = pathWord[start];
      var end = start + 1;
      while (end < l && pathWord[end] == w) {
        end++;
      }
      final window = path.sublist(start, end);
      final alts = _alternatives(window, wordMode: true);
      _Alt? best;
      var bestFused = _negInf;
      for (final alt in alts) {
        final candidate = <int>[...path.sublist(0, start), ...alt.window, ...path.sublist(end)];
        final f = _fusedFor(candidate, alt.className);
        if (best == null || f > bestFused) {
          best = alt;
          bestFused = f;
        }
      }
      final wordStatus = _str(wordBlock, ['status']);
      final show = _allows(wordStatus, req.chosen.contains('word'));
      final floor = _num(wordBlock, ['floor']) ?? 2.0;
      final flagged = <String, bool>{};
      for (final set in wordSets) {
        final tau = _num(wordBlock, ['presets', set, 'tau']) ?? double.infinity;
        final threshold = math.max(tau, floor);
        flagged[set] = show && best != null && bestFused >= threshold;
      }
      if (best != null) {
        out.add(EngineWordScore(
          word: w,
          fused: bestFused,
          label: best.label,
          className: best.className,
          flagged: Map.unmodifiable(flagged),
        ));
      }
      start = end;
    }
    return out;
  }

  // ---- step 11: lengthening (madd) ----

  EngineMadd _maddChecks(List<_Span> spans) {
    final maddBlock = ctx['madd'];
    if (maddBlock is! Map) return const EngineMadd(shortVowelMedianFrames: null, items: []);
    final minShort = (_dig(maddBlock, ['min_short_vowels']) as num?)?.toInt() ?? 0;
    final shortLengths = <int>[];
    for (var i = 0; i < path.length; i++) {
      final u = path[i];
      if (u >= 31 && u <= 33) {
        shortLengths.add(spans[i].end - spans[i].first);
      }
    }
    double? median;
    if (shortLengths.isNotEmpty) {
      shortLengths.sort();
      final n = shortLengths.length;
      median = n.isOdd ? shortLengths[n ~/ 2].toDouble() : (shortLengths[n ~/ 2 - 1] + shortLengths[n ~/ 2]) / 2.0;
    }
    final hasReading = shortLengths.length >= minShort && median != null && median > 0;
    final maddStatus = maddBlock['status'];
    final maddChosen = req.chosen.contains('madd');
    final items = <MaddItem>[];
    final lastUnit = path.length - 1;
    for (final entry in req.lengthening) {
      var cls = entry.maddClass;
      var scoring = entry.scoring;
      var aared = false;
      final i = entry.unit;
      if (i >= 0 && i < path.length && i == lastUnit - 1) {
        final follows = path[lastUnit];
        final inLastWord = pathWord[i] == pathWord[lastUnit];
        final stopRule = inLastWord &&
            follows >= 2 &&
            follows <= 29 &&
            (cls == 'fixed2' || cls == 'fixed2_none');
        if (stopRule) {
          cls = 'free';
          scoring = const [2, 4, 6];
          aared = true;
        }
      }
      double? ratio;
      if (hasReading) {
        final longLen = spans[i].end - spans[i].first;
        ratio = longLen / median;
      }
      // Class visibility.
      var show = _allows(maddStatus, maddChosen);
      if (cls == 'lazim') {
        final lazimStatus = _dig(maddBlock, ['cuts', 'lazim', 'status']);
        show = show && _allows(lazimStatus, req.chosen.contains('lazim'));
      }
      final counts = <String, int?>{};
      final flags = <String, bool>{};
      for (final set in lengthSets) {
        if (!hasReading || ratio == null) {
          counts[set] = null;
          flags[set] = false;
          continue;
        }
        Object? cuts = _dig(maddBlock, ['preset_cuts', set, cls]);
        cuts ??= _dig(maddBlock, ['cuts', cls]);
        cuts ??= _dig(maddBlock, ['preset_cuts', set, 'free']) ?? _dig(maddBlock, ['cuts', 'free']);
        if (cuts is! Map) {
          counts[set] = null;
          flags[set] = false;
          continue;
        }
        var c24 = _toDouble(cuts['2|4']);
        var c46 = _toDouble(cuts['4|6']);
        if (c24 == null || c46 == null) {
          counts[set] = null;
          flags[set] = false;
          continue;
        }
        // "when '4|6' is not above '2|4', '2|4' is used for it"
        if (!(c46 > c24)) c46 = c24;
        final count = ratio < c24 ? 2 : (ratio < c46 ? 4 : 6);
        counts[set] = count;
        flags[set] = show && !scoring.contains(count);
      }
      items.add(MaddItem(
        i: i,
        maddClass: cls,
        scoring: List.unmodifiable(scoring),
        aaredAtStop: aared,
        ratio: ratio,
        count: Map.unmodifiable(counts),
        flagged: Map.unmodifiable(flags),
      ));
    }
    return EngineMadd(shortVowelMedianFrames: median, items: List.unmodifiable(items));
  }

  // ---- step 12: qalqalah ----

  bool _isQalqalahLetter(int u) => u == 3 || u == 6 || u == 9 || u == 17 || u == 22;

  List<QalqalahScore> _qalqalahChecks(List<_Span> spans) {
    final block = ctx['qalqalah'];
    if (block is! Map) return const [];
    final show = _allows(block['status'], req.chosen.contains('qalqalah'));
    final attr = req.heads.attrQalqalah;
    final out = <QalqalahScore>[];
    final l = path.length;
    for (var i = 0; i < l; i++) {
      if (!_isQalqalahLetter(path[i])) continue;
      if (i + 1 < l && path[i + 1] >= _firstVowel && path[i + 1] <= _lastVowel) continue;
      final e = spans[i].end;
      final start = e + 2;
      final last = math.min(e + 14, attr.frames);
      double? pBurst;
      if (start < attr.frames && start < last) {
        var sum = 0.0;
        var n = 0;
        for (var f = start; f < last; f++) {
          sum += attr.at(f, 1) + attr.at(f, 2);
          n++;
        }
        if (n > 0) pBurst = sum / n;
      }
      final flags = <String, bool>{};
      for (final set in lengthSets) {
        final tau = _num(block, ['preset_tau', set]) ?? _num(block, const ['tau']) ?? double.infinity;
        flags[set] = show && pBurst != null && pBurst < tau;
      }
      out.add(QalqalahScore(i: i, pBurst: pBurst, flagged: Map.unmodifiable(flags)));
    }
    return out;
  }

  // ---- step 13: gemination (shadda) ----

  List<GeminationScore> _geminationChecks(List<_Span> spans) {
    final block = ctx['gemination'];
    if (block is! Map) return const [];
    final show = _allows(block['status'], req.chosen.contains('gemination'));
    final gem = req.heads.gem;
    final out = <GeminationScore>[];
    final indices = [...req.geminate]..sort();
    for (final i in indices) {
      if (i < 0 || i >= path.length) continue;
      final span = spans[i];
      double? pHeld;
      if (span.end > span.first && span.first < gem.frames) {
        final stop = math.min(span.end, gem.frames);
        var sum = 0.0;
        var n = 0;
        for (var f = span.first; f < stop; f++) {
          sum += gem.at(f, 1);
          n++;
        }
        if (n > 0) pHeld = sum / n;
      }
      final flags = <String, bool>{};
      for (final set in lengthSets) {
        final tau = _num(block, ['preset_tau', set]) ?? _num(block, const ['tau']) ?? double.infinity;
        flags[set] = show && pHeld != null && pHeld < tau;
      }
      out.add(GeminationScore(i: i, pHeld: pHeld, flagged: Map.unmodifiable(flags)));
    }
    return out;
  }
}

class _Span {
  const _Span(this.i, this.first, this.end);
  final int i;
  final int first;
  final int end;
}
