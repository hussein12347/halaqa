import 'package:flutter/material.dart';
import 'package:qcf_quran_plus/qcf_quran_plus.dart';

import '../../../../../../core/theme/theme.dart';
import '../../../../../../generated/l10n.dart';
import 'quran_index_helpers.dart';
import 'quran_number_badge.dart';

class JuzIndexCard extends StatelessWidget {
  const JuzIndexCard({
    super.key,
    required this.juzBoundary,
    required this.isArabicUi,
    required this.onTap,
  });

  final JuzBoundary juzBoundary;
  final bool isArabicUi;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    final firstSurah = juzBoundary.surahs.first;
    final lastSurah = juzBoundary.surahs.last;
    final firstAyah = juzBoundary.verses[firstSurah]?.first ?? 1;
    final lastAyah = juzBoundary.verses[lastSurah]?.last ?? 1;
    final startPage = getPageNumber(firstSurah, firstAyah);

    final firstName = isArabicUi
        ? getSurahNameArabic(firstSurah)
        : getSurahName(firstSurah);
    final lastName = isArabicUi
        ? getSurahNameArabic(lastSurah)
        : getSurahName(lastSurah);

    final displayJuz = formatQuranDigits(juzBoundary.id, isArabic: isArabicUi);
    final displayPage = formatQuranDigits(startPage, isArabic: isArabicUi);
    final displayFirstAyah = formatQuranDigits(firstAyah, isArabic: isArabicUi);
    final displayLastAyah = formatQuranDigits(lastAyah, isArabic: isArabicUi);

    return Container(
      decoration: AppGlassStyle.cardDecoration(context),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                QuranNumberBadge(number: displayJuz),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.quranJuzLabel(displayJuz),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '$firstName ($displayFirstAyah) ← $lastName ($displayLastAyah)',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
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

