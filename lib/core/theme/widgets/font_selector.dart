import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../generated/l10n.dart';
import '../theme_controller.dart';

/// اختيار الخط. كل خيار يظهر بشكله الحقيقي للمعاينة قبل الاختيار.
class FontSelector extends StatelessWidget {
  const FontSelector({super.key, this.spacing = 10});

  final double spacing;

  @override
  Widget build(BuildContext context) {
    final controller = ThemeScope.of(context);
    final sample = S.of(context).themeFontSample;

    return Wrap(
      spacing: spacing,
      runSpacing: spacing,
      children: [
        for (final font in controller.fonts)
          ChoiceChip(
            visualDensity: VisualDensity.compact,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            label: Text(
              '${font.label}  $sample',
              style: GoogleFonts.getFont(font.family, fontSize: 12.5),
            ),
            selected: font == controller.font,
            onSelected: (_) => controller.setFont(font),
          ),
      ],
    );
  }
}
