import 'package:flutter/material.dart';

import '../app_palette.dart';
import '../theme_controller.dart';
import 'theme_l10n.dart';

/// شبكة دوائر لاختيار لون التطبيق.
/// كل دائرة تظهر باللون الفعلي كما سيبدو في الوضع الحالي (فاتح/داكن).
class PaletteSelector extends StatelessWidget {
  const PaletteSelector({
    super.key,
    this.swatchSize = 52,
    this.spacing = 14,
    this.showSelectedName = true,
  });

  final double swatchSize;
  final double spacing;

  /// يعرض اسم اللوحة المختارة تحت العنوان.
  final bool showSelectedName;

  @override
  Widget build(BuildContext context) {
    final controller = ThemeScope.of(context);

    final wrap = Wrap(
      spacing: spacing,
      runSpacing: spacing,
      children: [
        for (final palette in controller.palettes)
          _PaletteSwatch(
            palette: palette,
            size: swatchSize,
            selected: palette == controller.palette,
            onTap: () => controller.setPalette(palette),
          ),
      ],
    );

    if (!showSelectedName) return wrap;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          controller.palette.localizedName(context),
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 12),
        wrap,
      ],
    );
  }
}

class _PaletteSwatch extends StatelessWidget {
  const _PaletteSwatch({
    required this.palette,
    required this.size,
    required this.selected,
    required this.onTap,
  });

  final AppPalette palette;
  final double size;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final name = palette.localizedName(context);

    final color = ColorScheme.fromSeed(
      seedColor: palette.seed,
      brightness: theme.brightness,
    ).primary;

    final onColor =
        ThemeData.estimateBrightnessForColor(color) == Brightness.dark
        ? Colors.white
        : Colors.black;

    return Tooltip(
      message: name,
      child: Semantics(
        button: true,
        selected: selected,
        label: name,
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              border: Border.all(
                color: selected
                    ? theme.colorScheme.onSurface
                    : Colors.transparent,
                width: 3,
              ),
            ),
            child: selected
                ? Icon(Icons.check_rounded, color: onColor)
                : null,
          ),
        ),
      ),
    );
  }
}
