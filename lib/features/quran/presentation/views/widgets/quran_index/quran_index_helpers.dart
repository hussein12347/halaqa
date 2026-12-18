import 'package:qcf_quran_plus/qcf_quran_plus.dart';

String formatQuranDigits(int value, {required bool isArabic}) {
  if (!isArabic) return '$value';
  const digits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
  return value.toString().split('').map((c) => digits[int.parse(c)]).join();
}

List<int> filterSurahs(String query) {
  final raw = query.trim();
  final normalized = normalizeArabicText(raw).toLowerCase();
  final numberQuery = int.tryParse(raw);

  return List<int>.generate(totalSurahCount, (i) => i + 1).where((surahNo) {
    if (normalized.isEmpty) return true;
    if (numberQuery != null && surahNo == numberQuery) return true;

    final ar = normalizeArabicText(getSurahNameArabic(surahNo)).toLowerCase();
    final en = getSurahName(surahNo).toLowerCase();
    final enMeaning = getSurahNameEnglish(surahNo).toLowerCase();

    return ar.contains(normalized) ||
        en.contains(normalized) ||
        enMeaning.contains(normalized);
  }).toList();
}

List<JuzBoundary> filterJuzs(String query) {
  final all = QuranRepository.instance.atlas.juzs;
  final raw = query.trim();
  if (raw.isEmpty) return all;

  final normalized = normalizeArabicText(raw).toLowerCase();
  final numberQuery = int.tryParse(raw);

  return all.where((j) {
    if (numberQuery != null && j.id == numberQuery) return true;
    return j.surahs.any((surahNo) {
      final ar = normalizeArabicText(getSurahNameArabic(surahNo)).toLowerCase();
      final en = getSurahName(surahNo).toLowerCase();
      return ar.contains(normalized) || en.contains(normalized);
    });
  }).toList();
}

List<int> filterQuarterIndices(String query) {
  final quarters = QuranRepository.instance.atlas.quarters;
  final raw = query.trim();
  if (raw.isEmpty) return List<int>.generate(quarters.length, (i) => i);

  final normalized = normalizeArabicText(raw).toLowerCase();
  final numberQuery = int.tryParse(raw);

  return [
    for (var i = 0; i < quarters.length; i++)
      if (_matchesQuarter(i, quarters[i], normalized, numberQuery)) i,
  ];
}

bool _matchesQuarter(
  int index,
  QuarterBoundary q,
  String normalized,
  int? numberQuery,
) {
  final hizb = (index ~/ 4) + 1;
  if (numberQuery != null &&
      (index + 1 == numberQuery || hizb == numberQuery)) {
    return true;
  }
  final ar = normalizeArabicText(getSurahNameArabic(q.surah)).toLowerCase();
  final en = getSurahName(q.surah).toLowerCase();
  final verse = normalizeArabicText(getVerse(q.surah, q.ayah)).toLowerCase();
  return ar.contains(normalized) ||
      en.contains(normalized) ||
      verse.contains(normalized);
}

