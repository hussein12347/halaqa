import 'package:flutter/material.dart';

/// لغة مدعومة في التطبيق.
///
/// الاسم يُعرض دائماً بلغته الأصلية (nativeName) حتى يجد المستخدم لغته
/// بسهولة مهما كانت لغة الواجهة الحالية.
@immutable
class AppLanguage {
  const AppLanguage({required this.code, required this.nativeName});

  /// رمز اللغة (ar, en, ...). يُحفظ في التخزين المحلي.
  final String code;

  /// اسم اللغة بلغتها.
  final String nativeName;

  Locale get locale => Locale(code);

  @override
  bool operator ==(Object other) => other is AppLanguage && other.code == code;

  @override
  int get hashCode => code.hashCode;
}

/// اللغات المتاحة. لازم تطابق ملفات الـ ARB الموجودة في المشروع.
abstract final class AppLanguages {
  static const arabic = AppLanguage(code: 'ar', nativeName: 'العربية');
  static const english = AppLanguage(code: 'en', nativeName: 'English');

  static const List<AppLanguage> all = [arabic, english];

  static List<Locale> get supportedLocales =>
      all.map((l) => l.locale).toList(growable: false);

  /// يرجع null إذا الرمز غير موجود (يعني: لغة الجهاز).
  static AppLanguage? byCode(String? code) {
    for (final language in all) {
      if (language.code == code) return language;
    }
    return null;
  }
}
