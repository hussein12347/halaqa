import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:qcf_quran_plus/qcf_quran_plus.dart';

import '../../../../../../core/theme/theme.dart';
import '../../../../../../core/utils/assets.dart';
import 'quran_index_helpers.dart';

class QuranIndexHero extends StatelessWidget {
  const QuranIndexHero({
    super.key,
    required this.lastPageIndex,
    required this.isArabicUi,
    required this.onContinueReading,
  });

  final int lastPageIndex;
  final bool isArabicUi;
  final VoidCallback onContinueReading;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    final pageNumber = (lastPageIndex + 1).clamp(1, totalPagesCount);
    final sections = getPageData(pageNumber);
    final surahNo = sections.isNotEmpty
        ? (sections.first['surah'] as num).toInt()
        : 1;
    final surahName =
        isArabicUi ? getSurahNameArabic(surahNo) : getSurahName(surahNo);
    final displayPage = formatQuranDigits(pageNumber, isArabic: isArabicUi);

    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 2),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: LinearGradient(
                begin: AlignmentDirectional.topStart,
                end: AlignmentDirectional.bottomEnd,
                stops: const [0.0, 0.52, 1.0],
                colors: [
                  Color.alphaBlend(
                    scheme.primary.withValues(alpha: isDark ? 0.24 : 0.16),
                    AppGlassStyle.glassTint(context),
                  ),
                  Color.alphaBlend(
                    scheme.secondary.withValues(alpha: isDark ? 0.20 : 0.12),
                    AppGlassStyle.glassTint(context),
                  ),
                  Color.alphaBlend(
                    (Color.lerp(
                              scheme.tertiary,
                              const Color(0xFFD97706),
                              0.42,
                            ) ??
                            scheme.tertiary)
                        .withValues(alpha: isDark ? 0.28 : 0.20),
                    AppGlassStyle.glassTint(context),
                  ),
                ],
              ),
              border: Border.all(
                color: AppGlassStyle.glassBorder(context),
                width: 1.15,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.34 : 0.11),
                  blurRadius: 24,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onContinueReading,
                child: Stack(
              children: [
                PositionedDirectional(
                  end: -16,
                  top: -24,
                  child: Container(
                    width: 170,
                    height: 170,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          const Color(0xFFF59E0B).withValues(alpha: 0.18),
                          const Color(0xFFF59E0B).withValues(alpha: 0.0),
                        ],
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: AppGlassStyle.pillDecoration(
                                context,
                                active: true,
                                radius: 14,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.menu_book_rounded,
                                    color: scheme.primary,
                                    size: 14,
                                  ),
                                  const SizedBox(width: 5),
                                  Text(
                                    isArabicUi ? 'آخر قراءة' : 'Last Read',
                                    style:
                                        theme.textTheme.labelMedium?.copyWith(
                                      fontSize: 11,
                                      color: scheme.primary,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              isArabicUi ? 'سورة $surahName' : surahName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.headlineSmall?.copyWith(
                                fontSize: 20,
                                color: scheme.onSurface,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: AppGlassStyle.pillDecoration(
                                context,
                                active: true,
                                radius: 18,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Flexible(
                                    child: Text(
                                      isArabicUi
                                          ? 'صفحة $displayPage • متابعة القراءة'
                                          : 'Page $displayPage • Continue',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: theme.textTheme.labelMedium
                                          ?.copyWith(
                                            fontSize: 11.5,
                                            color: scheme.primary,
                                            fontWeight: FontWeight.w700,
                                          ),
                                    ),
                                  ),
                                  const SizedBox(width: 5),
                                  Icon(
                                    Icons.arrow_forward_rounded,
                                    size: 15,
                                    color: scheme.primary,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Image.asset(
                        AppAssets.mushafPng,
                        width: 78,
                        height: 78,
                        fit: BoxFit.contain,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
    ),
    );
  }
}
