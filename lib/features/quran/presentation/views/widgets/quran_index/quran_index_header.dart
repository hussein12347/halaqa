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
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
      child: Column(
        children: [
          Container(
            clipBehavior: Clip.antiAlias,
            decoration: AppGlassStyle.decoration(
              context,
              radius: 20,
              withShadow: false,
              useGradient: false,
            ),
            child: TextField(
              controller: searchController,
              onChanged: onQueryChanged,
              decoration: InputDecoration(
                hintText: s.quranSearchHint,
                prefixIcon: Icon(Icons.search_rounded, color: scheme.primary),
                suffixIcon: query.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.close_rounded),
                        onPressed: onClearSearch,
                      )
                    : null,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(4),
            decoration: AppGlassStyle.decoration(
              context,
              radius: 20,
              withShadow: false,
              useGradient: false,
            ),
            child: Row(
              children: [
                for (final (tab, label, icon) in tabs)
                  Expanded(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () => onTabChanged(tab),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        curve: Curves.easeOutCubic,
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: selectedTab == tab
                            ? AppGlassStyle.pillDecoration(
                                context,
                                active: true,
                                radius: 16,
                              )
                            : BoxDecoration(
                                borderRadius: BorderRadius.circular(16),
                              ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              icon,
                              size: 18,
                              color: selectedTab == tab
                                  ? scheme.primary
                                  : scheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.labelLarge?.copyWith(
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

