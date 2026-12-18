import 'package:flutter/material.dart';

/// لوحة ألوان واحدة تعمل بنفس الجودة في الوضعين الفاتح والداكن.
///
/// نحدد لون أساسي واحد (seed) فقط، ويقوم Material 3 باشتقاق باقي الألوان
/// (primary, container, surface, outline ...) مع ضمان التباين المناسب
/// تلقائياً في كل وضع.
///
/// الاسم المعروض للمستخدم لا يُخزَّن هنا، بل يُؤخذ من `S.of(context)`
/// عبر `AppPaletteL10n.localizedName(context)` في `widgets/theme_l10n.dart`.
@immutable
class AppPalette {
  const AppPalette({required this.id, required this.seed});

  /// معرّف ثابت يُحفظ في التخزين المحلي (لا تغيّره بعد النشر).
  final String id;

  /// اللون الأساسي الذي تُشتق منه بقية الألوان.
  final Color seed;

  @override
  bool operator ==(Object other) => other is AppPalette && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

/// جميع اللوحات المتاحة في التطبيق.
abstract final class AppPalettes {
  static const blue = AppPalette(id: 'blue', seed: Color(0xFF1E6FD9));
  static const sky = AppPalette(id: 'sky', seed: Color(0xFF0284C7));
  static const cyan = AppPalette(id: 'cyan', seed: Color(0xFF06B6D4));
  static const ocean = AppPalette(id: 'ocean', seed: Color(0xFF0891B2));
  static const teal = AppPalette(id: 'teal', seed: Color(0xFF0D9488));
  static const emerald = AppPalette(id: 'emerald', seed: Color(0xFF059669));
  static const forest = AppPalette(id: 'forest', seed: Color(0xFF15803D));
  static const olive = AppPalette(id: 'olive', seed: Color(0xFF4D7C0F));
  static const lime = AppPalette(id: 'lime', seed: Color(0xFF65A30D));
  static const gold = AppPalette(id: 'gold', seed: Color(0xFFC8962E));
  static const amber = AppPalette(id: 'amber', seed: Color(0xFFD97706));
  static const orange = AppPalette(id: 'orange', seed: Color(0xFFEA580C));
  static const red = AppPalette(id: 'red', seed: Color(0xFFD92D20));
  static const crimson = AppPalette(id: 'crimson', seed: Color(0xFFBE123C));
  static const rose = AppPalette(id: 'rose', seed: Color(0xFFE11D48));
  static const pink = AppPalette(id: 'pink', seed: Color(0xFFEC4899));
  static const magenta = AppPalette(id: 'magenta', seed: Color(0xFFC026D3));
  static const purple = AppPalette(id: 'purple', seed: Color(0xFF9333EA));
  static const violet = AppPalette(id: 'violet', seed: Color(0xFF7C3AED));
  static const indigo = AppPalette(id: 'indigo', seed: Color(0xFF4F46E5));
  static const sand = AppPalette(id: 'sand', seed: Color(0xFFB48A5A));
  static const mocha = AppPalette(id: 'mocha', seed: Color(0xFF8D6E63));
  static const slate = AppPalette(id: 'slate', seed: Color(0xFF475569));
  static const charcoal = AppPalette(id: 'charcoal', seed: Color(0xFF334155));

  static const List<AppPalette> all = [
    blue,
    sky,
    cyan,
    ocean,
    teal,
    emerald,
    forest,
    olive,
    lime,
    gold,
    amber,
    orange,
    red,
    crimson,
    rose,
    pink,
    magenta,
    purple,
    violet,
    indigo,
    sand,
    mocha,
    slate,
    charcoal,
  ];

  static const AppPalette defaultPalette = blue;

  static AppPalette byId(String? id) =>
      all.firstWhere((p) => p.id == id, orElse: () => defaultPalette);
}
