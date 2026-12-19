import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../../../core/utils/assets.dart';

class QuranNumberBadge extends StatelessWidget {
  const QuranNumberBadge({super.key, required this.number});

  final String number;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return SizedBox(
      width: 42,
      height: 42,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SvgPicture.asset(
            AppAssets.rubElHizbSvg,
            width: 42,
            height: 42,
            colorFilter: ColorFilter.mode(scheme.primary, BlendMode.srcIn),
          ),
          Text(
            number,
            style: theme.textTheme.labelMedium?.copyWith(
              fontSize: 11,
              color: scheme.onSurface,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}
