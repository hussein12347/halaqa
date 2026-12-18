import 'package:flutter/material.dart';
import 'package:google_nav_bar/google_nav_bar.dart';

import '../../../../core/theme/theme.dart';
import 'nav_destination.dart';

class MobileNavBar extends StatelessWidget {
  const MobileNavBar({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onTabChange,
  });

  final List<NavDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onTabChange;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
        child: GlassSurface(
          radius: 30,
          blurSigma: 12,
          useGradient: false,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          child: GNav(
            selectedIndex: selectedIndex,
            onTabChange: onTabChange,
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            haptic: true,
            gap: 8,
            tabBorderRadius: 22,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            curve: Curves.easeOutCubic,
            duration: const Duration(milliseconds: 280),
            color: scheme.onSurfaceVariant,
            activeColor: scheme.primary,
            tabBackgroundColor: scheme.primary.withValues(
              alpha: isDark ? 0.22 : 0.14,
            ),
            tabActiveBorder: Border.all(
              color: scheme.primary.withValues(alpha: 0.34),
              width: 1,
            ),
            textStyle: theme.textTheme.labelLarge?.copyWith(
              color: scheme.primary,
              fontWeight: FontWeight.w700,
            ),
            iconSize: 22,
            tabs: [
              for (var i = 0; i < destinations.length; i++)
                GButton(
                  icon: destinations[i].fallbackIcon,
                  leading: buildNavSvgIcon(
                    destinations[i].svgPath,
                    color: selectedIndex == i
                        ? scheme.primary
                        : scheme.onSurfaceVariant,
                  ),
                  text: destinations[i].label,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

