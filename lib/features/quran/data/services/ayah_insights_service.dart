import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:halaqa/features/quran/data/data/ar_tafsir_data.dart';
import 'package:halaqa/features/quran/data/data/en_tafsir_data.dart';
import 'package:halaqa/features/quran/data/data/translate.dart';
import 'package:halaqa/features/quran/data/models/tadabour_model.dart';

/// Offline service for Talqeen-style Tafsir, Translation, and Tadabbur & Action.
class AyahInsightsService {
  AyahInsightsService._();

  static final AyahInsightsService instance = AyahInsightsService._();

  Map<String, dynamic>? _cachedTadabourJson;

  String getArabicTafsir(int surah, int verse) {
    try {
      final result = tafsir.firstWhere(
        (element) =>
            element['number'] == surah.toString() &&
            element['aya'] == verse.toString(),
        orElse: () => {'text': 'التفسير غير متوفر حالياً.'},
      );
      return result['text']?.toString() ?? 'التفسير غير متوفر حالياً.';
    } catch (_) {
      return 'حدث خطأ أثناء تحميل التفسير.';
    }
  }

  String getEnglishTafsir(int surah, int verse) {
    try {
      return enTafsir[surah - 1][verse - 1].toString();
    } catch (_) {
      return 'Tafsir not found.';
    }
  }

  String getEnglishTranslation(int surah, int verse) {
    try {
      final surahEntries = translateQuran[surah.toString()];
      if (surahEntries is List && verse - 1 < surahEntries.length) {
        return surahEntries[verse - 1]['text']?.toString() ??
            'Translation not found.';
      }
      return 'Translation not found.';
    } catch (_) {
      return 'Translation not found.';
    }
  }

  Future<List<TadabourModel>> getTadabourByPage({
    required int pageNumber,
    required bool isArabic,
  }) async {
    try {
      _cachedTadabourJson ??=
          jsonDecode(
                await rootBundle.loadString('assets/json/tadabour8.json'),
              )
              as Map<String, dynamic>;

      final key = isArabic ? 'tadbour_ar' : 'tadbour_en';
      final rawEntries = _cachedTadabourJson?[key];
      if (rawEntries is! List) return const [];

      return rawEntries
          .map((entry) {
            final map = Map<String, dynamic>.from(entry as Map);
            final pageValue = map['page_number'] ?? map['pageNumber'];
            final actualPage = pageValue is int
                ? pageValue
                : int.tryParse(pageValue?.toString() ?? '') ?? 0;
            return TadabourModel.fromJson({...map, 'page_number': actualPage});
          })
          .where((item) => item.pageNumber == pageNumber)
          .toList();
    } catch (_) {
      return const [];
    }
  }
}

