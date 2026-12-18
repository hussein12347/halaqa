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
      'sky' => s.themePaletteSky,
      'cyan' => s.themePaletteCyan,
      'ocean' => s.themePaletteOcean,
      'teal' => s.themePaletteTeal,
      'emerald' => s.themePaletteEmerald,
      'forest' => s.themePaletteForest,
      'olive' => s.themePaletteOlive,
      'lime' => s.themePaletteLime,
      'gold' => s.themePaletteGold,
      'amber' => s.themePaletteAmber,
      'orange' => s.themePaletteOrange,
      'red' => s.themePaletteRed,
      'crimson' => s.themePaletteCrimson,
      'rose' => s.themePaletteRose,
      'pink' => s.themePalettePink,
      'magenta' => s.themePaletteMagenta,
      'purple' => s.themePalettePurple,
      'violet' => s.themePaletteViolet,
      'indigo' => s.themePaletteIndigo,
      'sand' => s.themePaletteSand,
      'mocha' => s.themePaletteMocha,
      'slate' => s.themePaletteSlate,
      'charcoal' => s.themePaletteCharcoal,
      _ => id,
    };
  }
}
