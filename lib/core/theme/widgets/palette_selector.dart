import 'package:flutter/material.dart';

import '../app_palette.dart';
import '../theme_controller.dart';
import 'theme_l10n.dart';

/// شبكة دوائر احترافية ومتمركزة لاختيار لون التطبيق.
/// كل بطاقة تظهر تدرج اللون الأساسي والثانوي للوحة في الوضع الحالي (فاتح/داكن).
class PaletteSelector extends StatelessWidget {
  const PaletteSelector({
    super.key,
    this.swatchSize = 44,
    this.spacing = 12,
    this.showSelectedName = true,
  });

  final double swatchSize;
  final double spacing;

  /// يعرض اسم اللوحة المختارة في شارة أنيقة أعلى الشبكة.
  final bool showSelectedName;

  @override
  Widget build(BuildContext context) {
    final controller = ThemeScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    final wrap = Center(
      child: Wrap(
        alignment: WrapAlignment.center,
        runAlignment: WrapAlignment.center,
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
      ),
    );

    if (!showSelectedName) return wrap;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: scheme.primaryContainer.withValues(alpha: 0.7),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: scheme.primary.withValues(alpha: 0.25),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: scheme.primary,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                controller.palette.localizedName(context),
                style: theme.textTheme.labelLarge?.copyWith(
                  color: scheme.onPrimaryContainer,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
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

    final paletteScheme = ColorScheme.fromSeed(
      seedColor: palette.seed,
      brightness: theme.brightness,
      dynamicSchemeVariant: DynamicSchemeVariant.vibrant,
    );
    final primary = paletteScheme.primary;
    final secondary = paletteScheme.primaryContainer;

    final onColor =
        ThemeData.estimateBrightnessForColor(primary) == Brightness.dark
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
          borderRadius: BorderRadius.circular(16),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            width: 72,
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
            decoration: BoxDecoration(
              color: selected
                  ? primary.withValues(alpha: 0.12)
                  : theme.colorScheme.surfaceContainer,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: selected
                    ? primary
                    : theme.colorScheme.outlineVariant.withValues(alpha: 0.35),
                width: selected ? 1.8 : 1,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  width: size,
                  height: size,
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: selected ? primary : Colors.transparent,
                      width: 2,
                    ),
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [primary, primary, secondary],
                        stops: const [0.0, 0.58, 1.0],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: primary.withValues(alpha: selected ? 0.35 : 0.18),
                          blurRadius: selected ? 10 : 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: selected
                        ? Icon(Icons.check_rounded, color: onColor, size: 20)
                        : null,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: selected
                        ? theme.colorScheme.onSurface
                        : theme.colorScheme.onSurfaceVariant,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
