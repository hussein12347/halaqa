import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:halaqa/core/helpers/show_message.dart';
import 'package:halaqa/core/utils/assets.dart';
import 'package:halaqa/features/quran/data/models/tadabour_model.dart';
import 'package:halaqa/features/quran/data/services/ayah_insights_service.dart';
import 'package:halaqa/generated/l10n.dart';
import 'package:halaqa/router/app_router.dart';
import 'package:qcf_quran_plus/qcf_quran_plus.dart';

/// Full-screen Talqeen-style Tadabbur & Action page with 4 category tabs
/// (Stops, Guidance, Works, Meanings) and Selected-Ayah vs Full-Page toggle.
class AyahTadabourSheet {
  AyahTadabourSheet._();

  static Future<void> show(
    BuildContext context, {
    required int surah,
    required int verse,
  }) {
    final pageNumber = getPageNumber(surah, verse);
    return context.push<void>(
      AppRouter.kTadabourRoute,
      extra: TadabourRouteArgs(
        pageNumber: pageNumber,
        surahNumber: surah,
        ayaNumber: verse,
      ),
    );
  }
}

class TadabourView extends StatefulWidget {
  final int pageNumber;
  final int surahNumber;
  final int ayaNumber;

  const TadabourView({
    super.key,
    required this.pageNumber,
    required this.surahNumber,
    required this.ayaNumber,
  });

  @override
  State<TadabourView> createState() => _TadabourViewState();
}

class _TadabourViewState extends State<TadabourView> {
  bool _isAyahOnly = false;
  late Future<List<TadabourModel>> _future;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    _future = AyahInsightsService.instance.getTadabourByPage(
      pageNumber: widget.pageNumber,
      isArabic: isArabic,
    );
  }

  bool _isAyaMatch(TadabourModel item, int activeSurah, int activeAya) {
    if (item.suraNumber != null && item.suraNumber != activeSurah) {
      return false;
    }
    final start = item.startAya;
    final end = item.endAya;
    if (start != null && end != null) {
      return activeAya >= start && activeAya <= end;
    }
    if (start != null) return activeAya == start;
    if (end != null) return activeAya == end;
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

    final surahTitle = isArabic
        ? getSurahNameArabic(widget.surahNumber)
        : getSurahName(widget.surahNumber);

    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          centerTitle: true,
          title: Column(
            children: [
              Text(
                surahTitle,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: scheme.primary,
                ),
              ),
              Text(
                s.tadabburPageTitle(widget.pageNumber),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(62),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 820),
                child: Container(
                  height: 46,
                  margin: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerHighest.withValues(
                      alpha: 0.45,
                    ),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: TabBar(
                    dividerColor: Colors.transparent,
                    indicatorSize: TabBarIndicatorSize.tab,
                    indicator: BoxDecoration(
                      color: scheme.primary,
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.08),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    labelColor: scheme.onPrimary,
                    unselectedLabelColor: scheme.onSurfaceVariant,
                    labelStyle: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                    unselectedLabelStyle: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                    tabs: [
                      Tab(text: s.tadabburTabStops),
                      Tab(text: s.tadabburTabGuidance),
                      Tab(text: s.tadabburTabWorks),
                      Tab(text: s.tadabburTabMeanings),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        body: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 820),
            child: FutureBuilder<List<TadabourModel>>(
              future: _future,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                var tadabourList = snapshot.data ?? const [];
                if (_isAyahOnly) {
                  tadabourList = tadabourList
                      .where(
                        (item) => _isAyaMatch(
                          item,
                          widget.surahNumber,
                          widget.ayaNumber,
                        ),
                      )
                      .toList();
                }

                final stops = tadabourList
                    .where((e) => e.type == 'وقفة' || e.typeId == 1)
                    .toList();
                final guidances = tadabourList
                    .where((e) => e.type == 'توجيه' || e.typeId == 2)
                    .toList();
                final works = tadabourList
                    .where((e) => e.type == 'عمل' || e.typeId == 3)
                    .toList();
                final meanings = tadabourList
                    .where((e) => e.type == 'معاني' || e.typeId == 4)
                    .toList();

                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 10,
                      ),
                      child: CupertinoSlidingSegmentedControl<bool>(
                        groupValue: _isAyahOnly,
                        thumbColor: theme.cardColor,
                        children: {
                          true: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 10,
                            ),
                            child: Text(
                              s.tadabburAyahOnly(widget.ayaNumber),
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontSize: 13),
                            ),
                          ),
                          false: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 10,
                            ),
                            child: Text(
                              s.tadabburFullPage,
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontSize: 13),
                            ),
                          ),
                        },
                        onValueChanged: (value) {
                          if (value == null) return;
                          setState(() => _isAyahOnly = value);
                        },
                      ),
                    ),
                    Expanded(
                      child: TabBarView(
                        children: [
                          _TadabourListWidget(
                            list: stops,
                            defaultSurahNumber: widget.surahNumber,
                            defaultAyaNumber: widget.ayaNumber,
                            isAyahOnly: _isAyahOnly,
                            isArabic: isArabic,
                            isAyaMatch: _isAyaMatch,
                          ),
                          _TadabourListWidget(
                            list: guidances,
                            defaultSurahNumber: widget.surahNumber,
                            defaultAyaNumber: widget.ayaNumber,
                            isAyahOnly: _isAyahOnly,
                            isArabic: isArabic,
                            isAyaMatch: _isAyaMatch,
                          ),
                          _TadabourListWidget(
                            list: works,
                            defaultSurahNumber: widget.surahNumber,
                            defaultAyaNumber: widget.ayaNumber,
                            isAyahOnly: _isAyahOnly,
                            isArabic: isArabic,
                            isAyaMatch: _isAyaMatch,
                          ),
                          _TadabourListWidget(
                            list: meanings,
                            defaultSurahNumber: widget.surahNumber,
                            defaultAyaNumber: widget.ayaNumber,
                            isAyahOnly: _isAyahOnly,
                            isArabic: isArabic,
                            isAyaMatch: _isAyaMatch,
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _TadabourListWidget extends StatelessWidget {
  final List<TadabourModel> list;
  final int defaultSurahNumber;
  final int defaultAyaNumber;
  final bool isAyahOnly;
  final bool isArabic;
  final bool Function(TadabourModel, int, int) isAyaMatch;

  const _TadabourListWidget({
    required this.list,
    required this.defaultSurahNumber,
    required this.defaultAyaNumber,
    required this.isAyahOnly,
    required this.isArabic,
    required this.isAyaMatch,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    if (list.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(26),
              decoration: BoxDecoration(
                color: scheme.onSurface.withValues(alpha: 0.05),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.auto_stories_rounded,
                size: 64,
                color: scheme.onSurface.withValues(alpha: 0.35),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              S.of(context).tadabburEmptySection,
              style: TextStyle(
                color: scheme.onSurfaceVariant,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      itemCount: list.length,
      separatorBuilder: (_, _) => const SizedBox(height: 20),
      itemBuilder: (context, index) {
        final item = list[index];
        final isSelected =
            !isAyahOnly &&
            isAyaMatch(item, defaultSurahNumber, defaultAyaNumber);

        return _TadabourItemWidget(
          item: item,
          defaultSurahNumber: defaultSurahNumber,
          isSelected: isSelected,
          isArabic: isArabic,
        );
      },
    );
  }
}

class _TadabourItemWidget extends StatelessWidget {
  final TadabourModel item;
  final int defaultSurahNumber;
  final bool isSelected;
  final bool isArabic;

  const _TadabourItemWidget({
    required this.item,
    required this.defaultSurahNumber,
    required this.isSelected,
    required this.isArabic,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final surahNum = item.suraNumber ?? defaultSurahNumber;
    final surahLabel = isArabic
        ? getSurahNameArabic(surahNum)
        : getSurahName(surahNum);

    return Container(
      decoration: BoxDecoration(
        color: isSelected
            ? scheme.primary.withValues(alpha: 0.06)
            : theme.cardColor,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: isSelected
                ? scheme.primary.withValues(alpha: 0.14)
                : theme.shadowColor.withValues(alpha: 0.06),
            blurRadius: isSelected ? 28 : 20,
            offset: const Offset(0, 8),
          ),
        ],
        border: Border.all(
          color: isSelected
              ? scheme.primary.withValues(alpha: 0.75)
              : theme.dividerColor.withValues(alpha: 0.08),
          width: isSelected ? 1.5 : 1,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          children: [
            Positioned(
              top: -6,
              right: 8,
              child: Icon(
                Icons.format_quote_rounded,
                size: 56,
                color: scheme.primary.withValues(
                  alpha: isSelected ? 0.22 : 0.12,
                ),
              ),
            ),
            Positioned(
              top: -35,
              left: -20,
              child: Image.asset(
                AppAssets.ornamentPng,
                width: 200,
                height: 150,
                color: scheme.primary.withValues(
                  alpha: isSelected ? 0.45 : 0.28,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: scheme.primary.withValues(alpha: 0.09),
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(
                            color: scheme.primary.withValues(alpha: 0.18),
                          ),
                        ),
                        child: Text(
                          surahLabel,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: scheme.primary,
                          ),
                        ),
                      ),
                      const Spacer(),
                    ],
                  ),
                  if (item.ayahName != null && item.ayahName!.isNotEmpty) ...[
                    const SizedBox(height: 18),
                    SelectableText(
                      item.ayahName!,
                      textAlign: TextAlign.center,
                      textDirection: TextDirection.rtl,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        height: 1.85,
                      ),
                    ),
                  ],
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: Divider(
                          color: theme.dividerColor.withValues(alpha: 0.18),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Icon(
                          Icons.brightness_7_rounded,
                          size: 16,
                          color: scheme.primary.withValues(alpha: 0.45),
                        ),
                      ),
                      Expanded(
                        child: Divider(
                          color: theme.dividerColor.withValues(alpha: 0.18),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SelectableText(
                    item.text ?? '',
                    textAlign: TextAlign.justify,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      height: 1.8,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: IconButton(
                      tooltip: S.of(context).copyAction,
                      icon: Icon(
                        Icons.copy_rounded,
                        size: 18,
                        color: scheme.onSurfaceVariant,
                      ),
                      onPressed: () async {
                        await Clipboard.setData(
                          ClipboardData(text: item.text ?? ''),
                        );
                        ShowMessage.success(S.of(context).copiedMessage);
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
