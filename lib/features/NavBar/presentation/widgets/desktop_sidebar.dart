import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:sidebarx/sidebarx.dart';

import '../../../../core/theme/theme.dart';
import '../../../../core/utils/assets.dart';
import '../../../../generated/l10n.dart';
import 'nav_destination.dart';

class DesktopSidebar extends StatelessWidget {
  const DesktopSidebar({
    super.key,
    required this.controller,
    required this.destinations,
    required this.selectedIndex,
    required this.onSelectIndex,
  });

  final SidebarXController controller;
  final List<NavDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onSelectIndex;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final s = S.of(context);

    final baseDecoration = AppGlassStyle.decoration(
      context,
      radius: 26,
    );

    return SidebarX(
      controller: controller,
      theme: SidebarXTheme(
        width: 78,
        margin: const EdgeInsets.all(14),
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
        decoration: baseDecoration,
        hoverColor: scheme.surfaceContainerHighest.withValues(alpha: 0.6),
        hoverTextStyle: theme.textTheme.labelLarge?.copyWith(
          color: scheme.onSurface,
          fontWeight: FontWeight.w600,
        ),
        textStyle: theme.textTheme.labelLarge?.copyWith(
          color: scheme.onSurfaceVariant,
          fontWeight: FontWeight.w500,
        ),
        selectedTextStyle: theme.textTheme.labelLarge?.copyWith(
          color: scheme.primary,
          fontWeight: FontWeight.w700,
        ),
        itemMargin: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
        selectedItemMargin:
            const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
        itemPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        selectedItemPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        itemTextPadding: const EdgeInsets.symmetric(horizontal: 12),
        selectedItemTextPadding: const EdgeInsets.symmetric(horizontal: 12),
        itemDecoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
        ),
        selectedItemDecoration: AppGlassStyle.pillDecoration(
          context,
          active: true,
          radius: 18,
        ),
        iconTheme: IconThemeData(
          color: scheme.onSurfaceVariant,
          size: 22,
        ),
        selectedIconTheme: IconThemeData(
          color: scheme.primary,
          size: 22,
        ),
      ),
      extendedTheme: SidebarXTheme(
        width: 240,
        margin: const EdgeInsets.all(14),
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
        decoration: baseDecoration,
      ),
      headerDivider: Divider(
        color: scheme.outlineVariant.withValues(alpha: 0.35),
        height: 20,
        indent: 14,
        endIndent: 14,
      ),
      headerBuilder: (context, extended) {
        if (!extended) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: SvgPicture.asset(
              AppAssets.appIcon,
              width: 38,
              height: 38,
            ),
          );
        }
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            children: [
              SvgPicture.asset(
                AppAssets.appIcon,
                width: 42,
                height: 42,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      s.appName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      'v1.0.0',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
      toggleButtonBuilder: (context, extended) {
        return Padding(
          padding: const EdgeInsets.only(top: 8, bottom: 4),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => controller.toggleExtended(),
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 8),
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: scheme.outlineVariant.withValues(alpha: 0.35),
                ),
              ),
              child: Center(
                child: Icon(
                  extended
                      ? Icons.chevron_left_rounded
                      : Icons.chevron_right_rounded,
                  size: 20,
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
          ),
        );
      },
      items: [
        for (var i = 0; i < destinations.length; i++)
          SidebarXItem(
            iconBuilder: (selected, hovered) => buildNavSvgIcon(
              destinations[i].svgPath,
              color: selected
                  ? scheme.onPrimaryContainer
                  : hovered
                      ? scheme.onSurface
                      : scheme.onSurfaceVariant,
            ),
            label: destinations[i].label,
            onTap: () => onSelectIndex(i),
          ),
      ],
    );
  }
}

