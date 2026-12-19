import 'package:flutter/material.dart';

import '../../../generated/l10n.dart';
import '../theme_controller.dart';

/// مفتاح تفعيل الوضع الأسود العميق (AMOLED) في الوضع الداكن.
class AmoledSwitchTile extends StatelessWidget {
  const AmoledSwitchTile({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = ThemeScope.of(context);
    final s = S.of(context);

    return Card(
      margin: EdgeInsets.zero,
      child: SwitchListTile(
        dense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
        title: Text(
          s.themeAmoledTitle,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
          ),
        ),
        subtitle: Text(
          s.themeAmoledSubtitle,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        value: controller.amoled,
        onChanged: controller.setAmoled,
      ),
    );
  }
}

/// زر استعادة إعدادات المظهر الافتراضية.
class ResetThemeButton extends StatelessWidget {
  const ResetThemeButton({super.key});

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: ThemeScope.of(context).reset,
      icon: const Icon(Icons.restore_rounded),
      label: Text(S.of(context).themeReset),
    );
  }
}
