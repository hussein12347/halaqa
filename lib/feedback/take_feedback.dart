// Turns the feedback engine's result for one finished take into what the screen shows:
// flagged places (heard against what the ayah has), lengthening flags with the rule citations
// of the dataset join, and the per-word readout. It adds no thresholds and decides nothing:
// every flag and value comes from `evaluateTake` and the loaded model's calibration.
//
// Only the validated checks the screen shows are read here (site classes, lengthening and
// the per-word readout). Experimental checks are not chosen, and ghunna/tafkeem are never
// flagged.
import 'engine.dart';
import 'reference_table.dart';

/// Plain-English descriptions of the engine's site classes. They say what was heard, never
/// what the learner did or what a ruling would be.
const Map<String, String> siteClassDescriptions = {
  'vowel_sub': 'a different vowel was heard',
  'vowel_del': 'a vowel was left out',
  'vowel_ins': 'an extra vowel was heard',
  'short_to_long': 'a short vowel was held long',
  'long_to_short': 'a long vowel was held short',
  'cons_sub': 'a different consonant was heard',
  'cons_del': 'a consonant was left out',
  'insertion': 'an extra sound was heard',
};

String describeSiteClass(String? siteClass) => siteClassDescriptions[siteClass] ?? 'a place was flagged';

String tokenNameOf(List<String> tokenNames, int id) =>
    id >= 0 && id < tokenNames.length ? tokenNames[id] : '?';

class FlaggedSite {
  const FlaggedSite({required this.site, required this.siteClass, required this.score});

  final EngineSite site;
  final String siteClass;
  final SiteClassScore score;

  /// 1-based word index in the ayah.
  int get wordNumber => site.word + 1;

  String heard(List<String> tokenNames) => score.alternative.map((id) => tokenNameOf(tokenNames, id)).join(' ');

  String expected(List<String> tokenNames) => site.window.map((id) => tokenNameOf(tokenNames, id)).join(' ');
}

class FlaggedMadd {
  const FlaggedMadd({required this.item, required this.entry, required this.ruleId, required this.rule});

  final MaddItem item;
  final MaddEntry? entry;
  final String? ruleId;
  final RuleEntry? rule;

  int? get heardCount => item.count['strict'];

  List<int> get acceptedCounts => item.scoring;
}

/// What one finished take shows under the strict presets and validated checks only.
class TakeFeedbackView {
  TakeFeedbackView._({
    required this.sites,
    required this.madd,
    required this.flaggedWords,
  });

  factory TakeFeedbackView.from({
    required FeedbackResult result,
    required ReferenceTable? table,
    required int surah,
    required int ayah,
    required List<String> tokenNames,
    String sitePreset = 'strict',
    String lengthPreset = 'strict',
    String wordPreset = 'strict',
  }) {
    final siteFlags = <FlaggedSite>[];
    for (final site in result.sites) {
      final flags = site.flagged[sitePreset];
      final cls = flags?.siteClass;
      if (cls == null) continue;
      final score = site.classes[cls];
      if (score == null) continue;
      siteFlags.add(FlaggedSite(site: site, siteClass: cls, score: score));
    }

    final ayahRef = table?.ayah(surah, ayah);
    final maddByUnit = {for (final e in ayahRef?.madd ?? const <MaddEntry>[]) e.unit: e};

    final maddFlags = <FlaggedMadd>[];
    for (final item in result.madd.items) {
      if (item.flagged[lengthPreset] != true) continue;
      final entry = maddByUnit[item.i];
      final ruleId = entry?.citationRuleId(aaredAtStop: item.aaredAtStop);
      maddFlags.add(FlaggedMadd(item: item, entry: entry, ruleId: ruleId, rule: table?.rule(ruleId)));
    }

    final flaggedWords = <EngineWordScore>[
      for (final w in result.words)
        if (w.flagged[wordPreset] == true) w,
    ];

    return TakeFeedbackView._(
      sites: List.unmodifiable(siteFlags),
      madd: List.unmodifiable(maddFlags),
      flaggedWords: List.unmodifiable(flaggedWords),
    );
  }

  final List<FlaggedSite> sites;
  final List<FlaggedMadd> madd;
  final List<EngineWordScore> flaggedWords;

  int get flagCount => sites.length + madd.length + flaggedWords.length;

  bool get isEmpty => flagCount == 0;
}
