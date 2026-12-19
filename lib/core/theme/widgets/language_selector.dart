import 'package:flutter/material.dart';

import '../../../generated/l10n.dart';
import '../theme_controller.dart';

/// اختيار لغة التطبيق: "لغة الجهاز" + كل اللغات المدعومة.
class LanguageSelector extends StatelessWidget {
  const LanguageSelector({super.key, this.spacing = 10});

  final double spacing;

  @override
  Widget build(BuildContext context) {
    final controller = ThemeScope.of(context);
    final s = S.of(context);

    return Wrap(
      spacing: spacing,
      runSpacing: spacing,
      children: [
        ChoiceChip(
          visualDensity: VisualDensity.compact,
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          avatar: const Icon(Icons.phone_android_rounded, size: 16),
          label: Text(s.themeLanguageSystem),
          selected: controller.locale == null,
          onSelected: (_) => controller.setLocale(null),
        ),
        for (final language in controller.languages)
          ChoiceChip(
            visualDensity: VisualDensity.compact,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            label: Text(language.nativeName),
            selected: controller.language == language,
            onSelected: (_) => controller.setLocale(language.locale),
          ),
      ],
    );
  }
}

/// زر سريع (للـ AppBar مثلاً) يفتح قائمة اللغات.
class LanguageMenuButton extends StatelessWidget {
  const LanguageMenuButton({super.key});

  static const _systemValue = 'system';

  @override
  Widget build(BuildContext context) {
    final controller = ThemeScope.of(context);
    final s = S.of(context);
    final current = controller.language?.code ?? _systemValue;

    return PopupMenuButton<String>(
      tooltip: s.themeLanguageTooltip,
      icon: const Icon(Icons.translate_rounded),
      initialValue: current,
      onSelected: (value) => controller.setLocale(
        value == _systemValue ? null : Locale(value),
      ),
      itemBuilder: (_) => [
        PopupMenuItem(
          value: _systemValue,
          child: Text(s.themeLanguageSystem),
        ),
        for (final language in controller.languages)
          PopupMenuItem(value: language.code, child: Text(language.nativeName)),
      ],
    );
  }
}
