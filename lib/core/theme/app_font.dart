import 'package:flutter/foundation.dart';

/// خط من Google Fonts يدعم العربية.
///
/// [family] لازم يطابق اسم الخط في google_fonts بالظبط
/// (مثلاً: 'Cairo' أو 'IBM Plex Sans Arabic').
@immutable
class AppFont {
  const AppFont({required this.id, required this.label, required this.family});

  /// معرّف ثابت يُحفظ في التخزين المحلي.
  final String id;

  /// الاسم المعروض للمستخدم.
  final String label;

  /// اسم العائلة في Google Fonts.
  final String family;

  @override
  bool operator ==(Object other) => other is AppFont && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

/// الخطوط المتاحة. كلها تدعم الحروف العربية.
abstract final class AppFonts {
  static const cairo = AppFont(id: 'cairo', label: 'Cairo', family: 'Cairo');
  static const tajawal = AppFont(
    id: 'tajawal',
    label: 'Tajawal',
    family: 'Tajawal',
  );
  static const almarai = AppFont(
    id: 'almarai',
    label: 'Almarai',
    family: 'Almarai',
  );
  static const ibmPlexArabic = AppFont(
    id: 'ibm_plex_arabic',
    label: 'IBM Plex Sans Arabic',
    family: 'IBM Plex Sans Arabic',
  );
  static const notoSansArabic = AppFont(
    id: 'noto_sans_arabic',
    label: 'Noto Sans Arabic',
    family: 'Noto Sans Arabic',
  );
  static const notoKufi = AppFont(
    id: 'noto_kufi',
    label: 'Noto Kufi Arabic',
    family: 'Noto Kufi Arabic',
  );
  static const readexPro = AppFont(
    id: 'readex_pro',
    label: 'Readex Pro',
    family: 'Readex Pro',
  );
  static const rubik = AppFont(id: 'rubik', label: 'Rubik', family: 'Rubik');
  static const changa = AppFont(
    id: 'changa',
    label: 'Changa',
    family: 'Changa',
  );
  static const elMessiri = AppFont(
    id: 'el_messiri',
    label: 'El Messiri',
    family: 'El Messiri',
  );
  static const amiri = AppFont(id: 'amiri', label: 'Amiri', family: 'Amiri');

  static const List<AppFont> all = [
    cairo,
    tajawal,
    almarai,
    ibmPlexArabic,
    notoSansArabic,
    notoKufi,
    readexPro,
    rubik,
    changa,
    elMessiri,
    amiri,
  ];

  static const AppFont defaultFont = cairo;

  static AppFont byId(String? id) =>
      all.firstWhere((f) => f.id == id, orElse: () => defaultFont);
}
