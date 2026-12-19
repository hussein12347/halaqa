import 'package:flutter/material.dart';
import 'package:qcf_quran_plus/qcf_quran_plus.dart';

import '../../../../../../core/theme/theme.dart';
import '../../../../../../generated/l10n.dart';
import 'quran_index_helpers.dart';
import 'quran_number_badge.dart';

class SurahIndexCard extends StatelessWidget {
  const SurahIndexCard({
    super.key,
    required this.surahNumber,
    required this.isArabicUi,
    required this.onTap,
  });

  final int surahNumber;
  final bool isArabicUi;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    final arabicName = getSurahNameArabic(surahNumber);
    final englishName = getSurahName(surahNumber);
    final englishMeaning = getSurahNameEnglish(surahNumber);
    final isMakki = getPlaceOfRevelation(surahNumber) == 'Makkah';

    final displayNo = formatQuranDigits(surahNumber, isArabic: isArabicUi);
    final displayAyahs =
        formatQuranDigits(getVerseCount(surahNumber), isArabic: isArabicUi);
    final displayPage =
        formatQuranDigits(getPageNumber(surahNumber, 1), isArabic: isArabicUi);
    final displayJuz =
        formatQuranDigits(getJuzNumber(surahNumber, 1), isArabic: isArabicUi);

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
                QuranNumberBadge(number: displayNo),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              isArabicUi ? arabicName : englishName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: isMakki
                                  ? scheme.primaryContainer
                                      .withValues(alpha: 0.75)
                                  : scheme.secondaryContainer
                                      .withValues(alpha: 0.85),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              isMakki ? s.quranMakki : s.quranMadani,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: isMakki
                                    ? scheme.onPrimaryContainer
                                    : scheme.onSecondaryContainer,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        isArabicUi
                            ? '${s.quranAyahsCount(displayAyahs)} • ${s.quranJuzLabel(displayJuz)}'
                            : '$englishMeaning • ${s.quranAyahsCount(displayAyahs)}',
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
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    if (!isArabicUi)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 2),
                        child: Text(
                          arabicName,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontSize: 15,
                            color: scheme.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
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
              ],
            ),
          ),
        ),
      ),
    );
  }
}

