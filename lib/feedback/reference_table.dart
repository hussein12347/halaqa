// The dataset join table (`assets/reference_table.json`) and its rule citations, read by the
// app's feedback screen. Built once by `tools/build_reference_table.py` from the public
// quran-tajweed-phonetics dataset; the 150 MB dataset itself is not part of the project.
import 'dart:convert';

/// One lengthening (madd) entry of an ayah, by its unit index without word bars.
class MaddEntry {
  const MaddEntry({
    required this.unit,
    required this.maddClass,
    required this.scoring,
    required this.rule,
    required this.aaredRule,
  });

  final int unit;
  final String maddClass;
  final List<int> scoring;

  /// The dataset rule id the citation shows for this entry.
  final String rule;

  /// `R189_AARED` when the phone carries it, else null; shown when the engine reads the
  /// vowel as `free` at the stop (`aared_at_stop`).
  final String? aaredRule;

  /// The rule id to show under a flag, per the engine page's "Where the books state the rule".
  String? citationRuleId({required bool aaredAtStop}) => aaredAtStop ? aaredRule : rule;
}

class GeminateEntry {
  const GeminateEntry({required this.unit, required this.rule});

  final int unit;

  /// One of the dataset's shadda rule ids, or null at the noon-sakinah + ra/lam places
  /// (no citation there).
  final String? rule;
}

class QalqalahEntry {
  const QalqalahEntry({required this.unit, required this.rule});

  final int unit;
  final String rule;
}

/// One ayah's data: its Uthmani text (for the screen) and the dataset join entries.
class AyahReference {
  const AyahReference({required this.text, required this.madd, required this.geminate, required this.qalqalah});

  final String text;
  final List<MaddEntry> madd;
  final List<GeminateEntry> geminate;
  final List<QalqalahEntry> qalqalah;
}

/// One acceptable citation row (`quoted`, `bayt`, `on_cited_page` or `located`) as the dataset
/// gives it. `excerpt` is absent when the row carries a `remark`.
class CitationRow {
  const CitationRow({
    this.cited,
    required this.statusCode,
    this.work,
    this.workAr,
    this.author,
    this.edition,
    this.volume,
    this.page,
    this.bayt,
    this.url,
    this.excerpt,
    this.remark,
  });

  final String? cited;
  final String statusCode;
  final String? work;
  final String? workAr;
  final String? author;
  final String? edition;
  final String? volume;
  final String? page;
  final String? bayt;
  final String? url;
  final String? excerpt;
  final String? remark;

  factory CitationRow.fromJson(Map<String, dynamic> m) {
    String? s(Object? v) => v?.toString();
    return CitationRow(
      cited: s(m['cited']),
      statusCode: s(m['status']) ?? '',
      work: s(m['work']),
      workAr: s(m['work_ar']),
      author: s(m['author']),
      edition: s(m['edition']),
      volume: s(m['volume']),
      page: s(m['page']),
      bayt: s(m['bayt']),
      url: s(m['url']),
      excerpt: s(m['excerpt']),
      remark: s(m['remark']),
    );
  }
}

/// A rule id kept in the table: its Arabic and English names and, when one exists, its first
/// acceptable citation row.
class RuleEntry {
  const RuleEntry({required this.nameAr, required this.nameEn, required this.row});

  final String? nameAr;
  final String? nameEn;
  final CitationRow? row;
}

/// The status of a citation row in the screen's words, per the engine page. Null for a status
/// the screen never shows (`candidate`, `not_found`, `note`).
String? citationStatusWords(String statusCode) {
  switch (statusCode) {
    case 'quoted':
      return 'The quoted words are on this page';
    case 'bayt':
      return 'The cited bayt is on this page';
    case 'on_cited_page':
      return "This page holds the rule's terms";
    case 'located':
      return "Found in this work by the rule's terms";
    default:
      return null;
  }
}

class ReferenceTable {
  ReferenceTable._(this.ayat, this.rules, this._ayahsBySurah);

  final Map<String, AyahReference> ayat;
  final Map<String, RuleEntry> rules;
  final Map<int, List<int>> _ayahsBySurah;

  static String key(int surah, int ayah) => '$surah:$ayah';

  AyahReference? ayah(int surah, int ayah) => ayat[key(surah, ayah)];

  RuleEntry? rule(String? ruleId) => ruleId == null ? null : rules[ruleId];

  List<int> get surahNumbers {
    final numbers = _ayahsBySurah.keys.toList()..sort();
    return numbers;
  }

  List<int> ayahsOf(int surah) => _ayahsBySurah[surah] ?? const <int>[];

  static ReferenceTable parse(String source) {
    final root = jsonDecode(source) as Map<String, dynamic>;
    final ayatJson = (root['ayat'] as Map).cast<String, dynamic>();
    final rulesJson = (root['rules'] as Map).cast<String, dynamic>();

    final ayat = <String, AyahReference>{};
    final bySurah = <int, List<int>>{};
    for (final entry in ayatJson.entries) {
      final parts = entry.key.split(':');
      final surah = int.tryParse(parts.first);
      final ayahNo = parts.length > 1 ? int.tryParse(parts[1]) : null;
      final m = (entry.value as Map).cast<String, dynamic>();

      final madd = <MaddEntry>[];
      final rawM = m['m'];
      if (rawM is List) {
        for (final e in rawM) {
          if (e is! List || e.length < 4) continue;
          madd.add(MaddEntry(
            unit: (e[0] as num).toInt(),
            maddClass: e[1] as String,
            scoring: [for (final s in (e[2] as List)) (s as num).toInt()],
            rule: e[3] as String,
            aaredRule: e.length > 4 && e[4] != null ? e[4] as String : null,
          ));
        }
      }

      final geminate = <GeminateEntry>[];
      final rawG = m['g'];
      if (rawG is List) {
        for (final e in rawG) {
          if (e is! List || e.length < 2) continue;
          geminate.add(GeminateEntry(
            unit: (e[0] as num).toInt(),
            rule: e[1] == null ? null : e[1] as String,
          ));
        }
      }

      final qalqalah = <QalqalahEntry>[];
      final rawQ = m['q'];
      if (rawQ is List) {
        for (final e in rawQ) {
          if (e is! List || e.length < 2) continue;
          qalqalah.add(QalqalahEntry(unit: (e[0] as num).toInt(), rule: e[1] as String));
        }
      }

      ayat[entry.key] = AyahReference(
        text: m['t'] as String? ?? '',
        madd: List.unmodifiable(madd),
        geminate: List.unmodifiable(geminate),
        qalqalah: List.unmodifiable(qalqalah),
      );
      if (surah != null && ayahNo != null) {
        bySurah.putIfAbsent(surah, () => <int>[]).add(ayahNo);
      }
    }
    for (final list in bySurah.values) {
      list.sort();
    }

    final rules = <String, RuleEntry>{};
    for (final entry in rulesJson.entries) {
      final m = (entry.value as Map).cast<String, dynamic>();
      final rowJson = m['row'];
      rules[entry.key] = RuleEntry(
        nameAr: m['name_ar'] as String?,
        nameEn: m['name_en'] as String?,
        row: rowJson is Map ? CitationRow.fromJson(rowJson.cast<String, dynamic>()) : null,
      );
    }

    return ReferenceTable._(Map.unmodifiable(ayat), Map.unmodifiable(rules), bySurah);
  }
}
