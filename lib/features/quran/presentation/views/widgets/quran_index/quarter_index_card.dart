import 'package:flutter/material.dart';
import 'package:qcf_quran_plus/qcf_quran_plus.dart';

import '../../../../../../core/theme/theme.dart';
import '../../../../../../generated/l10n.dart';
import 'quran_index_helpers.dart';
import 'quran_number_badge.dart';

class QuarterIndexCard extends StatelessWidget {
  const QuarterIndexCard({
    super.key,
    required this.quarterIndex,
    required this.quarter,
    required this.isArabicUi,
    required this.onTap,
  });

  final int quarterIndex;
  final QuarterBoundary quarter;
  final bool isArabicUi;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    final hizb = (quarterIndex ~/ 4) + 1;
    final quarterInHizb = (quarterIndex % 4) + 1;
    final startPage = getPageNumber(quarter.surah, quarter.ayah);

    final displayQuarter =
        formatQuranDigits(quarterIndex + 1, isArabic: isArabicUi);
    final displayHizb = formatQuranDigits(hizb, isArabic: isArabicUi);
    final displayAyah = formatQuranDigits(quarter.ayah, isArabic: isArabicUi);
    final displayPage = formatQuranDigits(startPage, isArabic: isArabicUi);

    final hizbLabel = switch (quarterInHizb) {
      1 => s.quranHizbLabel(displayHizb),
      2 => s.quranQuarter1(displayHizb),
      3 => s.quranQuarter2(displayHizb),
      _ => s.quranQuarter3(displayHizb),
    };

    final surahName = isArabicUi
        ? getSurahNameArabic(quarter.surah)
        : getSurahName(quarter.surah);

    return Container(
      decoration: AppGlassStyle.cardDecoration(context),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              children: [
                QuranNumberBadge(number: displayQuarter),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              hizbLabel,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '$surahName : $displayAyah',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: scheme.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        getVerse(quarter.surah, quarter.ayah),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textDirection: TextDirection.rtl,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: scheme.primaryContainer.withValues(alpha: 0.45),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    s.quranPageLabel(displayPage),
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: scheme.onPrimaryContainer,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

