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

    final button = SegmentedButton<ThemeMode>(
      showSelectedIcon: false,
      segments: [
        ButtonSegment(
          value: ThemeMode.system,
          icon: const Icon(Icons.brightness_auto_rounded),
          label: Text(s.themeModeSystem),
        ),
        ButtonSegment(
          value: ThemeMode.light,
          icon: const Icon(Icons.light_mode_rounded),
          label: Text(s.themeModeLight),
        ),
        ButtonSegment(
          value: ThemeMode.dark,
          icon: const Icon(Icons.dark_mode_rounded),
          label: Text(s.themeModeDark),
        ),
      ],
      selected: {controller.themeMode},
      onSelectionChanged: (selection) =>
          controller.setThemeMode(selection.first),
    );

    return expanded ? SizedBox(width: double.infinity, child: button) : button;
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
