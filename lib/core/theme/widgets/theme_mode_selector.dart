import 'package:flutter/material.dart';

import '../../../generated/l10n.dart';
import '../theme_controller.dart';

/// اختيار وضع التطبيق: تلقائي / فاتح / داكن.
class ThemeModeSelector extends StatelessWidget {
  const ThemeModeSelector({super.key, this.expanded = true});

  /// يمدد الأزرار على عرض الشاشة كاملاً.
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final controller = ThemeScope.of(context);
    final s = S.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    final options = <(ThemeMode, String, IconData)>[
      (ThemeMode.system, s.themeModeSystem, Icons.brightness_auto_rounded),
      (ThemeMode.light, s.themeModeLight, Icons.light_mode_rounded),
      (ThemeMode.dark, s.themeModeDark, Icons.dark_mode_rounded),
    ];

    final selector = Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest.withValues(
          alpha: isDark ? 0.45 : 0.55,
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.45),
        ),
      ),
      child: Row(
        children: [
          for (final (mode, label, icon) in options)
            Expanded(
              child: InkWell(
                borderRadius: BorderRadius.circular(11),
                onTap: () => controller.setThemeMode(mode),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeOutCubic,
                  padding: const EdgeInsets.symmetric(
                    vertical: 8,
                    horizontal: 4,
                  ),
                  decoration: controller.themeMode == mode
                      ? BoxDecoration(
                          color: scheme.primary.withValues(
                            alpha: isDark ? 0.26 : 0.16,
                          ),
                          borderRadius: BorderRadius.circular(11),
                          border: Border.all(
                            color: scheme.primary.withValues(alpha: 0.36),
                          ),
                        )
                      : BoxDecoration(
                          borderRadius: BorderRadius.circular(11),
                        ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        icon,
                        size: 16,
                        color: controller.themeMode == mode
                            ? scheme.primary
                            : scheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: controller.themeMode == mode
                                ? FontWeight.w700
                                : FontWeight.w600,
                            color: controller.themeMode == mode
                                ? scheme.primary
                                : scheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );

    return expanded ? SizedBox(width: double.infinity, child: selector) : selector;
  }
}

/// زر سريع (للـ AppBar مثلاً) يبدّل بين الفاتح والداكن.
class ThemeModeToggleButton extends StatelessWidget {
  const ThemeModeToggleButton({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = ThemeScope.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return IconButton(
      tooltip: S.of(context).themeToggleTooltip,
      onPressed: () =>
          controller.setThemeMode(isDark ? ThemeMode.light : ThemeMode.dark),
      icon: AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        transitionBuilder: (child, animation) =>
            RotationTransition(turns: animation, child: child),
        child: Icon(
          isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
          key: ValueKey(isDark),
        ),
      ),
    );
  }
}
