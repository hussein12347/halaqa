import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:qcf_quran_plus/qcf_quran_plus.dart';

import '../../../../../../core/utils/assets.dart';
import '../../../../../../generated/l10n.dart';

class _TopBarPageData {
  const _TopBarPageData({
    required this.surahAr,
    required this.surahEn,
    required this.juz,
    required this.hizbAr,
    required this.hizbEn,
  });

  final String surahAr;
  final String surahEn;
  final int juz;
  final String hizbAr;
  final String hizbEn;
}

class _TopBarCache {
  _TopBarCache._();

  static final ValueNotifier<bool> ready = ValueNotifier<bool>(false);
  static List<_TopBarPageData?>? _pages;
  static bool _building = false;

  static _TopBarPageData? get(int pageNumber) {
    if (_pages == null) {
      unawaited(_ensureBuilt());
      return null;
    }
    if (pageNumber < 1 || pageNumber >= _pages!.length) return null;
    return _pages![pageNumber];
  }

  static Future<void> _ensureBuilt() async {
    if (_building || _pages != null) return;
    _building = true;
    try {
      // Snapshot raw inputs on main isolate (already in memory), then build in background isolate.
      final rawInputs = <({
        int page,
        int surah,
        int startAyah,
        String surahAr,
        String surahEn,
        int juz,
        String hizbAr,
        String hizbEn,
      })>[];

      for (var p = 1; p <= totalPagesCount; p++) {
        final sections = getPageData(p);
        if (sections.isEmpty) continue;
        final first = sections.first as Map;
        final surah = (first['surah'] as num).toInt();
        final startAyah = (first['start'] as num).toInt();
        rawInputs.add((
          page: p,
          surah: surah,
          startAyah: startAyah,
          surahAr: getSurahNameArabic(surah),
          surahEn: getSurahName(surah),
          juz: getJuzNumber(surah, startAyah),
          hizbAr: getHizbTextByPage(p, isArabic: true),
          hizbEn: getHizbTextByPage(p, isArabic: false),
        ));
      }

      _pages = await compute(_buildTableInIsolate, rawInputs);
      ready.value = true;
    } finally {
      _building = false;
    }
  }

  static List<_TopBarPageData?> _buildTableInIsolate(
    List<({
      int page,
      int surah,
      int startAyah,
      String surahAr,
      String surahEn,
      int juz,
      String hizbAr,
      String hizbEn,
    })> inputs,
  ) {
    final table = List<_TopBarPageData?>.filled(totalPagesCount + 1, null);
    for (final item in inputs) {
      table[item.page] = _TopBarPageData(
        surahAr: item.surahAr,
        surahEn: item.surahEn,
        juz: item.juz,
        hizbAr: item.hizbAr,
        hizbEn: item.hizbEn,
      );
    }
    return table;
  }
}

class QuranTopBarWidget extends StatelessWidget {
  const QuranTopBarWidget({
    super.key,
    required this.pageNumber,
    required this.pageController,
  });

  final int pageNumber;
  final PageController pageController;

  static _TopBarPageData? _lastShownData;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: ValueListenableBuilder<bool>(
        valueListenable: _TopBarCache.ready,
        builder: (context, _, __) {
          final data = _TopBarCache.get(pageNumber) ?? _lastShownData;
          if (data == null) return const SizedBox(height: 36);
          _lastShownData = data;

          final theme = Theme.of(context);
          final isDark = theme.brightness == Brightness.dark;
          final isArabic = Localizations.localeOf(context).languageCode == 'ar';
          final surahName = isArabic ? data.surahAr : data.surahEn;
          final juzDisplay =
              isArabic ? _toArabicNumber(data.juz) : '${data.juz}';

          return Stack(
            alignment: Alignment.center,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        surahName,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontSize: 13.5,
                          height: 1.15,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        ' - ${S.of(context).quranJuzLabel(juzDisplay)}',
                        style: theme.textTheme.labelSmall?.copyWith(
                          fontSize: 11,
                          height: 1.15,
                          color: theme.hintColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  SvgPicture.asset(
                    pageNumber % 2 == 0
                        ? AppAssets.pageLeftSvg
                        : AppAssets.pageRightSvg,
                    colorFilter: ColorFilter.mode(
                      isDark ? Colors.white : Colors.black,
                      BlendMode.srcIn,
                    ),
                    height: 22,
                  ),
                ],
              ),
              _QuranPageCounterWidget(
                pageNumber: pageNumber,
                pageController: pageController,
                hizbText: isArabic ? data.hizbAr : data.hizbEn,
              ),
            ],
          );
        },
      ),
    );
  }
}

class _QuranPageCounterWidget extends StatelessWidget {
  const _QuranPageCounterWidget({
    required this.pageNumber,
    required this.pageController,
    required this.hizbText,
  });

  final int pageNumber;
  final PageController pageController;
  final String hizbText;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black87;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final showHizbText = hizbText.isNotEmpty;
    final pageText = isArabic ? _toArabicNumber(pageNumber) : '$pageNumber';

    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: () => _showGoToPageDialog(context),
      child: !showHizbText
          ? Stack(
              alignment: Alignment.center,
              children: [
                Image.asset(
                  isDark
                      ? AppAssets.mainPageNumNoInvertPng
                      : AppAssets.mainPageNumNoPng,
                  fit: BoxFit.fill,
                  gaplessPlayback: true,
                  width: 52,
                  height: 22,
                ),
                Text(
                  pageText,
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontSize: 11,
                    color: textColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            )
          : SizedBox(
              height: 26,
              width: 134,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Image.asset(
                    isDark
                        ? AppAssets.mainPageNumInvertPng
                        : AppAssets.mainPageNumPng,
                    fit: BoxFit.fill,
                    gaplessPlayback: true,
                    width: 134,
                    height: 26,
                  ),
                  Directionality(
                    textDirection: TextDirection.rtl,
                    child: Row(
                      children: [
                        const SizedBox(width: 8),
                        Expanded(
                          flex: 3,
                          child: Center(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                pageText,
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: textColor,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 7,
                          child: Center(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                hizbText,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: textColor,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Future<void> _showGoToPageDialog(BuildContext context) async {
    final target = await showDialog<int>(
      context: context,
      builder: (_) => _GoToPageDialog(initialPage: pageNumber),
    );

    if (target != null &&
        target >= 1 &&
        target <= totalPagesCount &&
        pageController.hasClients) {
      pageController.jumpToPage(target - 1);
    }
  }
}

class _GoToPageDialog extends StatefulWidget {
  final int initialPage;

  const _GoToPageDialog({required this.initialPage});

  @override
  State<_GoToPageDialog> createState() => _GoToPageDialogState();
}

class _GoToPageDialogState extends State<_GoToPageDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: '${widget.initialPage}');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return AlertDialog(
      title: Text(s.goToPageTitle),
      content: TextField(
        controller: _controller,
        keyboardType: TextInputType.number,
        autofocus: true,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        decoration: InputDecoration(
          hintText: '1 - $totalPagesCount',
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        onSubmitted: (val) {
          final parsed = int.tryParse(val);
          Navigator.of(context).pop(parsed);
        },
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(s.cancelAction),
        ),
        FilledButton(
          onPressed: () {
            final parsed = int.tryParse(_controller.text);
            Navigator.of(context).pop(parsed);
          },
          child: Text(s.goAction),
        ),
      ],
    );
  }
}

String _toArabicNumber(int number) {
  const arabicNumbers = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
  return number.toString().split('').map((d) => arabicNumbers[int.parse(d)]).join();
}
