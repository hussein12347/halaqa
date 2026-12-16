import 'package:flutter/material.dart';

// عدّل المسار حسب مكان ملف flutter_intl المولّد في مشروعك.
import '../../../generated/l10n.dart';
import '../app_palette.dart';

/// يجلب اسم اللوحة المترجم من `S.of(context)`.
extension AppPaletteL10n on AppPalette {
  String localizedName(BuildContext context) {
    final s = S.of(context);
    return switch (id) {
      'blue' => s.themePaletteBlue,
      'indigo' => s.themePaletteIndigo,
      'violet' => s.themePaletteViolet,
      'rose' => s.themePaletteRose,
      'red' => s.themePaletteRed,
      'orange' => s.themePaletteOrange,
      'gold' => s.themePaletteGold,
      'emerald' => s.themePaletteEmerald,
      'teal' => s.themePaletteTeal,
      'ocean' => s.themePaletteOcean,
      'mocha' => s.themePaletteMocha,
      'slate' => s.themePaletteSlate,
      _ => id,
    };
  }
}
