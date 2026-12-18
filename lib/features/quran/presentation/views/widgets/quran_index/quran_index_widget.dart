import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:qcf_quran_plus/qcf_quran_plus.dart';

import '../../../../../../core/theme/theme.dart';
import '../../../../../../generated/l10n.dart';
import '../../../../../../router/app_router.dart';
import '../../../../data/repos/quran_repo_impl.dart';
import 'juz_index_card.dart';
import 'quarter_index_card.dart';
import 'quran_index_header.dart';
import 'quran_index_hero.dart';
import 'quran_index_helpers.dart';
import 'surah_index_card.dart';

class QuranIndexWidget extends StatefulWidget {
  const QuranIndexWidget({super.key});

  @override
  State<QuranIndexWidget> createState() => _QuranIndexWidgetState();
}

class _QuranIndexWidgetState extends State<QuranIndexWidget> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  QuranIndexTab _tab = QuranIndexTab.surahs;
  int _lastSavedPageIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadLastPage();
  }

  Future<void> _loadLastPage() async {
    final saved = await QuranRepoImpl().getQuranLastPage();
    if (!mounted || saved == null) return;
    setState(() => _lastSavedPageIndex = saved);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openQuranAtPage(BuildContext context, int pageNumber, String title) {
    context
        .push<void>(AppRouter.kQuranPageRoute, extra: pageNumber - 1)
        .then((_) => _loadLastPage());
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final l10n = S.of(context);

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton(
        tooltip: l10n.notesTitle,
        onPressed: () => context.push(AppRouter.kNotesRoute),
        child: const Icon(Icons.bookmarks_outlined),
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 12, 18, 0),
                child: Builder(
                  builder: (context) {
                    final theme = Theme.of(context);
                    final scheme = theme.colorScheme;

                    return Row(
                      children: [
                        Expanded(
                          child: Text(
                            l10n.quranKareemTitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                              letterSpacing: isArabic ? 0 : -0.4,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Material(
                          color: Colors.transparent,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(24),
                            onTap: () =>
                                context.push(AppRouter.kQuranSearchRoute),
                            child: Ink(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 9,
                              ),
                              decoration: AppGlassStyle.pillDecoration(
                                context,
                                radius: 24,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.search_rounded,
                                    size: 18,
                                    color: scheme.primary,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    l10n.searchAyahTitle,
                                    style: theme.textTheme.labelLarge?.copyWith(
                                      color: scheme.onSurface,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Icon(
                                    Icons.mic_none_rounded,
                                    size: 17,
                                    color: scheme.primary,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            Expanded(
              child: CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: QuranIndexHero(
                      lastPageIndex: _lastSavedPageIndex,
                      isArabicUi: isArabic,
                      onContinueReading: () {
                        final page =
                            (_lastSavedPageIndex + 1).clamp(1, totalPagesCount);
                        final sections = getPageData(page);
                        final surahNo = sections.isNotEmpty
                            ? (sections.first['surah'] as num).toInt()
                            : 1;
                        final title = isArabic
                            ? getSurahNameArabic(surahNo)
                            : getSurahName(surahNo);
                        _openQuranAtPage(context, page, title);
                      },
                    ),
                  ),
                  SliverPersistentHeader(
                    pinned: true,
                    delegate: _PinnedHeaderDelegate(
                      height: 148,
                      child: ColoredBox(
                        color: Theme.of(context)
                            .colorScheme
                            .surface
                            .withValues(alpha: 0.92),
                        child: SingleChildScrollView(
                          physics: const NeverScrollableScrollPhysics(),
                          child: QuranIndexHeader(
                            searchController: _searchController,
                            query: _query,
                            selectedTab: _tab,
                            onQueryChanged: (v) => setState(() => _query = v),
                            onClearSearch: () {
                              _searchController.clear();
                              setState(() => _query = '');
                            },
                            onTabChanged: (t) => setState(() => _tab = t),
                          ),
                        ),
                      ),
                    ),
                  ),
                  switch (_tab) {
                    QuranIndexTab.surahs => _buildSurahs(context, isArabic),
                    QuranIndexTab.juz => _buildJuzs(context, isArabic),
                    QuranIndexTab.quarters => _buildQuarters(context, isArabic),
                  },
                ],
              ),
            ),
          ],
        ),
      ),
    ),
    );
  }

  Widget _buildSurahs(BuildContext context, bool isArabic) {
    final surahs = filterSurahs(_query);
    return _ResponsiveIndexList(
      itemCount: surahs.length,
      itemBuilder: (context, index) {
        final surahNo = surahs[index];
        final name = isArabic
            ? getSurahNameArabic(surahNo)
            : getSurahName(surahNo);
        return SurahIndexCard(
          surahNumber: surahNo,
          isArabicUi: isArabic,
          onTap: () => _openQuranAtPage(
            context,
            getPageNumber(surahNo, 1),
            name,
          ),
        );
      },
    );
  }

  Widget _buildJuzs(BuildContext context, bool isArabic) {
    final s = S.of(context);
    final juzs = filterJuzs(_query);
    return _ResponsiveIndexList(
      itemCount: juzs.length,
      itemBuilder: (context, index) {
        final juz = juzs[index];
        final firstSurah = juz.surahs.first;
        final firstAyah = juz.verses[firstSurah]?.first ?? 1;
        final page = getPageNumber(firstSurah, firstAyah);
        final title = s.quranJuzLabel(
          formatQuranDigits(juz.id, isArabic: isArabic),
        );
        return JuzIndexCard(
          juzBoundary: juz,
          isArabicUi: isArabic,
          onTap: () => _openQuranAtPage(context, page, title),
        );
      },
    );
  }

  Widget _buildQuarters(BuildContext context, bool isArabic) {
    final quarters = QuranRepository.instance.atlas.quarters;
    final indices = filterQuarterIndices(_query);
    return _ResponsiveIndexList(
      itemCount: indices.length,
      itemBuilder: (context, i) {
        final qIndex = indices[i];
        final q = quarters[qIndex];
        final page = getPageNumber(q.surah, q.ayah);
        final title = isArabic
            ? getSurahNameArabic(q.surah)
            : getSurahName(q.surah);
        return QuarterIndexCard(
          quarterIndex: qIndex,
          quarter: q,
          isArabicUi: isArabic,
          onTap: () => _openQuranAtPage(context, page, title),
        );
      },
    );
  }
}

class _ResponsiveIndexList extends StatelessWidget {
  const _ResponsiveIndexList({
    required this.itemCount,
    required this.itemBuilder,
  });

  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    if (itemCount == 0) {
      return SliverFillRemaining(
        hasScrollBody: false,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.menu_book_outlined,
                size: 48,
                color: scheme.onSurfaceVariant,
              ),
              const SizedBox(height: 12),
              Text(
                s.quranNoResults,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      );
    }

    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final listBottomPadding = bottomInset > 0 ? bottomInset + 12 : 20.0;

    return SliverLayoutBuilder(
      builder: (context, constraints) {
        if (constraints.crossAxisExtent >= 680) {
          return SliverPadding(
            padding: EdgeInsets.fromLTRB(16, 4, 16, listBottomPadding),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 400,
                mainAxisExtent: 92,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              delegate: SliverChildBuilderDelegate(
                itemBuilder,
                childCount: itemCount,
              ),
            ),
          );
        }

        return SliverPadding(
          padding: EdgeInsets.fromLTRB(16, 4, 16, listBottomPadding),
          sliver: SliverList.separated(
            itemCount: itemCount,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: itemBuilder,
          ),
        );
      },
    );
  }
}

class _PinnedHeaderDelegate extends SliverPersistentHeaderDelegate {
  const _PinnedHeaderDelegate({
    required this.height,
    required this.child,
  });

  final double height;
  final Widget child;

  @override
  double get minExtent => height;

  @override
  double get maxExtent => height;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return SizedBox(height: height, child: child);
  }

  @override
  bool shouldRebuild(covariant _PinnedHeaderDelegate oldDelegate) {
    return oldDelegate.height != height || oldDelegate.child != child;
  }
}
