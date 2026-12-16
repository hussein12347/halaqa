import 'package:flutter/material.dart';

import '../../../generated/l10n.dart';
import 'font_selector.dart';
import 'language_selector.dart';
import 'palette_selector.dart';
import 'theme_extras.dart';
import 'theme_mode_selector.dart';

/// كل إعدادات المظهر واللغة في ويدجت واحد: الوضع، اللون، الخط، اللغة، AMOLED، الاستعادة.
/// يرجع Column، فتقدر تضعه داخل أي ListView أو شاشة إعدادات.
class ThemeSettingsSection extends StatelessWidget {
  const ThemeSettingsSection({
    super.key,
    this.showModeSelector = true,
    this.showPalettes = true,
    this.showFonts = true,
    this.showLanguages = true,
    this.showAmoled = true,
    this.showReset = true,
    this.sectionSpacing = 28,
  });

  final bool showModeSelector;
  final bool showPalettes;
  final bool showFonts;
  final bool showLanguages;
  final bool showAmoled;
  final bool showReset;
  final double sectionSpacing;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);

    final sections = <Widget>[
      if (showModeSelector)
        _Section(title: s.themeModeTitle, child: const ThemeModeSelector()),
      if (showPalettes)
        _Section(title: s.themeColorTitle, child: const PaletteSelector()),
      if (showFonts)
        _Section(title: s.themeFontTitle, child: const FontSelector()),
      if (showLanguages)
        _Section(title: s.themeLanguageTitle, child: const LanguageSelector()),
      if (showAmoled) const AmoledSwitchTile(),
      if (showReset) const Center(child: ResetThemeButton()),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < sections.length; i++) ...[
          if (i > 0) SizedBox(height: sectionSpacing),
          sections[i],
        ],
      ],
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 12),
        child,
      ],
    );
  }
}
