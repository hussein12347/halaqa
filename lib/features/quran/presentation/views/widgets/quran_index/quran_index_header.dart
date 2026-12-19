import 'package:flutter/material.dart';

import '../../../../../../core/theme/theme.dart';
import '../../../../../../generated/l10n.dart';

enum QuranIndexTab { surahs, juz, quarters }

class QuranIndexHeader extends StatelessWidget {
  const QuranIndexHeader({
    super.key,
    required this.searchController,
    required this.query,
    required this.selectedTab,
    required this.onQueryChanged,
    required this.onClearSearch,
    required this.onTabChanged,
  });

  final TextEditingController searchController;
  final String query;
  final QuranIndexTab selectedTab;
  final ValueChanged<String> onQueryChanged;
  final VoidCallback onClearSearch;
  final ValueChanged<QuranIndexTab> onTabChanged;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    final tabs = [
      (QuranIndexTab.surahs, s.quranTabSurahs, Icons.menu_book_rounded),
      (QuranIndexTab.juz, s.quranTabJuz, Icons.layers_outlined),
      (
        QuranIndexTab.quarters,
        s.quranTabQuarters,
        Icons.pie_chart_outline_rounded,
      ),
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
      child: Column(
        children: [
          Container(
            clipBehavior: Clip.antiAlias,
            decoration: AppGlassStyle.decoration(
              context,
              radius: 18,
              withShadow: false,
              useGradient: false,
            ),
            child: TextField(
              controller: searchController,
              onChanged: onQueryChanged,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontSize: 13.5,
                color: scheme.onSurface,
              ),
              decoration: InputDecoration(
                isDense: true,
                hintText: s.quranSearchHint,
                prefixIcon: Icon(
                  Icons.search_rounded,
                  size: 19,
                  color: scheme.primary,
                ),
                prefixIconConstraints: const BoxConstraints(
                  minWidth: 38,
                  minHeight: 38,
                ),
                suffixIconConstraints: const BoxConstraints(
                  minWidth: 38,
                  minHeight: 38,
                ),
                suffixIcon: query.isNotEmpty
                    ? IconButton(
                        padding: EdgeInsets.zero,
                        iconSize: 18,
                        icon: const Icon(Icons.close_rounded),
                        onPressed: onClearSearch,
                      )
                    : null,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                filled: false,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 11,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(3),
            decoration: AppGlassStyle.decoration(
              context,
              radius: 18,
              withShadow: false,
              useGradient: false,
            ),
            child: Row(
              children: [
                for (final (tab, label, icon) in tabs)
                  Expanded(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () => onTabChanged(tab),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        curve: Curves.easeOutCubic,
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        decoration: selectedTab == tab
                            ? AppGlassStyle.pillDecoration(
                                context,
                                active: true,
                                radius: 14,
                              )
                            : BoxDecoration(
                                borderRadius: BorderRadius.circular(14),
                              ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              icon,
                              size: 16,
                              color: selectedTab == tab
                                  ? scheme.primary
                                  : scheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 5),
                            Flexible(
                              child: Text(
                                label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.labelLarge?.copyWith(
                                  fontSize: 12.5,
                                  color: selectedTab == tab
                                      ? scheme.onPrimaryContainer
                                      : scheme.onSurfaceVariant,
                                  fontWeight: selectedTab == tab
                                      ? FontWeight.w700
                                      : FontWeight.w500,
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
          ),
        ],
      ),
    );
  }
}

