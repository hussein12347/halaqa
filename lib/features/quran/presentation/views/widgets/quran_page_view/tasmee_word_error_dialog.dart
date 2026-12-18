import 'package:flutter/material.dart';
import 'package:halaqa/core/helpers/hive_helper.dart';
import 'package:halaqa/core/helpers/show_message.dart';
import 'package:halaqa/core/theme/theme.dart';
import 'package:halaqa/features/quran/data/models/tasmee_error_model.dart';
import 'package:halaqa/features/quran/data/services/quran_tasmee_service.dart';
import 'package:halaqa/generated/l10n.dart';
import 'package:qcf_quran_plus/qcf_quran_plus.dart';
import 'package:quran_tarteel/quran_tarteel.dart';

/// Formats a raw `TajweedRule` string into a clean localized label.
String formatTasmeeRuleLabel(String? raw, bool isArabic, S l10n) {
  if (raw == null || raw.isEmpty) return l10n.tasmeeTajweedWarnings;
  final lower = raw.toLowerCase();
  if (lower.contains('maddmonfasel')) {
    return isArabic ? 'المد المنفصل' : 'Madd Munfasil';
  }
  if (lower.contains('maddmottasel')) {
    return isArabic ? 'المد المتصل' : 'Madd Muttasil';
  }
  if (lower.contains('maddaared')) {
    return isArabic ? 'مد عارض للسكون' : 'Madd Arid';
  }
  if (lower.contains('maddlazem')) {
    return isArabic ? 'المد اللازم' : 'Madd Lazim';
  }
  if (lower.contains('madd')) return isArabic ? 'أحكام المد' : 'Madd';
  if (lower.contains('ghunnah')) return isArabic ? 'الغنة' : 'Ghunnah';
  if (lower.contains('qalqalah')) return isArabic ? 'القلقلة' : 'Qalqalah';
  if (lower.contains('shaddah')) return isArabic ? 'الشدة' : 'Shaddah';
  if (lower.contains('tashkeel')) return isArabic ? 'التشكيل' : 'Tashkeel';
  final cleaned = raw
      .replaceAll("Instance of '", '')
      .replaceAll("'", '')
      .replaceAll('Rule', '')
      .trim();
  return cleaned.isEmpty ? l10n.tasmeeTajweedWarnings : cleaned;
}

String _ruleTypeLabel(TajweedRuleType? type, bool isArabic, S l10n) {
  switch (type) {
    case TajweedRuleType.maddNormal:
      return isArabic ? 'المد الطبيعي' : 'Natural Madd';
    case TajweedRuleType.maddMonfasel:
      return isArabic ? 'المد المنفصل' : 'Madd Munfasil';
    case TajweedRuleType.maddMottasel:
    case TajweedRuleType.maddMottaselPause:
      return isArabic ? 'المد المتصل' : 'Madd Muttasil';
    case TajweedRuleType.maddAared:
      return isArabic ? 'المد العارض للسكون' : 'Madd Arid';
    case TajweedRuleType.maddLazem:
      return isArabic ? 'المد اللازم' : 'Madd Lazim';
    case TajweedRuleType.maddLeen:
      return isArabic ? 'مد اللين' : 'Madd Leen';
    case TajweedRuleType.qalqalah:
      return isArabic ? 'القلقلة' : 'Qalqalah';
    case TajweedRuleType.shaddah:
      return isArabic ? 'الشدة' : 'Shaddah';
    case TajweedRuleType.ghunnah:
      return isArabic ? 'الغنة' : 'Ghunnah';
    case TajweedRuleType.plainLetter:
      return isArabic ? 'نطق الحرف' : 'Letter Articulation';
    case TajweedRuleType.other:
    case null:
      return l10n.tasmeeTajweedWarnings;
  }
}

/// Builds a human-readable explanation of what went wrong in a [TasmeeMistakeItem].
String formatTasmeeMistakeDetails(
  TasmeeMistakeItem mistake,
  bool isArabic,
  S l10n,
) {
  if (mistake.verdict == WordEvaluationVerdict.skipped) {
    return l10n.skippedWordDetails;
  }
  if (mistake.details.isEmpty) {
    return formatTasmeeRuleLabel(mistake.ruleName, isArabic, l10n);
  }

  final lines = <String>[];
  for (final err in mistake.details) {
    final ruleLabel = err.errorType == ErrorCategory.tashkeel
        ? (isArabic ? 'التشكيل' : 'Tashkeel')
        : err.errorType == ErrorCategory.normal
            ? (isArabic ? 'الحروف' : 'Letters')
            : _ruleTypeLabel(err.expectedRule?.ruleType, isArabic, l10n);

    String reason;
    if (err.durationStatus == TajweedDurationStatus.underheld) {
      if (err.actualDuration != null && err.expectedDuration != null) {
        reason = isArabic
            ? 'زمن أقصر من المطلوب (${err.actualDuration!.toStringAsFixed(2)}ث بدلاً من ${err.expectedDuration!.toStringAsFixed(2)}ث)'
            : 'Held too short (${err.actualDuration!.toStringAsFixed(2)}s vs ${err.expectedDuration!.toStringAsFixed(2)}s)';
      } else {
        reason = isArabic ? 'تقصير في زمن الحكم' : 'Duration held too short';
      }
    } else if (err.durationStatus == TajweedDurationStatus.overheld) {
      if (err.actualDuration != null && err.expectedDuration != null) {
        reason = isArabic
            ? 'إطالة زائدة (${err.actualDuration!.toStringAsFixed(2)}ث بدلاً من ${err.expectedDuration!.toStringAsFixed(2)}ث)'
            : 'Held too long (${err.actualDuration!.toStringAsFixed(2)}s vs ${err.expectedDuration!.toStringAsFixed(2)}s)';
      } else {
        reason = isArabic ? 'إطالة زائدة في زمن الحكم' : 'Duration held too long';
      }
    } else if (err.speechErrorType == SpeechErrorType.delete) {
      reason = isArabic ? 'لم يظهر الصوت بوضوح' : 'Missing or unclear sound';
    } else if (err.speechErrorType == SpeechErrorType.insert) {
      reason = isArabic ? 'زيادة في الصوت' : 'Extra sound inserted';
    } else {
      reason = isArabic ? 'اختلاف في النطق' : 'Pronunciation mismatch';
    }

    final pred = phoneticToReadableArabic(err.predictedPh);
    final exp = phoneticToReadableArabic(err.expectedPh);
    final phDiff = exp.isNotEmpty && pred.isNotEmpty && exp != pred
        ? ' ($pred ← $exp)'
        : '';

    lines.add('• $ruleLabel: $reason$phDiff');
  }
  return lines.join('\n');
}

/// Converts internal phonetic notation (e.g. `وaدخuلu`) into readable Arabic
/// script with Tashkeel (`وَدخُلُ`).
String phoneticToReadableArabic(String? raw) {
  if (raw == null || raw.isEmpty) return '';
  var s = raw
      .replaceAll(RegExp(r'<[^>]*>'), ' ')
      .replaceAll('|', ' ')
      .replaceAll('eps', '')
      .replaceAll('\u06BA', 'ن');
  s = s
      .replaceAll(RegExp(r'a{2,}', caseSensitive: false), '\u064Eا')
      .replaceAll(RegExp(r'i{2,}', caseSensitive: false), '\u0650ي')
      .replaceAll(RegExp(r'u{2,}', caseSensitive: false), '\u064Fو')
      .replaceAll(RegExp(r'a', caseSensitive: false), '\u064E')
      .replaceAll(RegExp(r'i', caseSensitive: false), '\u0650')
      .replaceAll(RegExp(r'u', caseSensitive: false), '\u064F')
      .replaceAll(RegExp(r'[A-Za-z]+'), '');
  return s.replaceAll(RegExp(r'\s+'), ' ').trim();
}

String? resolveMistakeSpokenText(TasmeeMistakeItem mistake) {
  final asr = phoneticToReadableArabic(mistake.spokenText);
  if (asr.isNotEmpty) return asr;
  final parts = mistake.details
      .map((e) => phoneticToReadableArabic(e.predictedPh))
      .where((p) => p.isNotEmpty)
      .toList();
  return parts.isEmpty ? null : parts.join(' ');
}

String resolveMistakeExpectedText(TasmeeMistakeItem mistake) {
  return mistake.wordText;
}

/// Dialog shown when tapping a yellow or red word during Tasmee' (or a saved
/// error word), allowing the user to inspect and save/remove it in Hive.
class TasmeeWordErrorDialog extends StatelessWidget {
  final int surah;
  final int verse;
  final int wordIndex;
  final String wordText;
  final String errorLabel;
  final int colorHex;
  final String? spokenText;
  final String? expectedText;
  final String? detailsText;

  const TasmeeWordErrorDialog({
    super.key,
    required this.surah,
    required this.verse,
    required this.wordIndex,
    required this.wordText,
    required this.errorLabel,
    required this.colorHex,
    this.spokenText,
    this.expectedText,
    this.detailsText,
  });

  static String errorId(int surah, int verse, int wordIndex) =>
      '${surah}_${verse}_$wordIndex';

  static Future<void> showFromMistake(
    BuildContext context, {
    required TasmeeMistakeItem mistake,
  }) {
    final l10n = S.of(context);
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final isSkipped = mistake.verdict == WordEvaluationVerdict.skipped;
    final label = isSkipped
        ? l10n.tasmeeSkippedWordLabel
        : formatTasmeeRuleLabel(mistake.ruleName, isArabic, l10n);
    final color = isSkipped ? 0xFFEF4444 : 0xFFF59E0B;
    final detailsText = formatTasmeeMistakeDetails(mistake, isArabic, l10n);
    final spokenText = resolveMistakeSpokenText(mistake);
    final expectedText = resolveMistakeExpectedText(mistake);

    return showDialog<void>(
      context: context,
      builder: (_) => TasmeeWordErrorDialog(
        surah: mistake.surah,
        verse: mistake.ayah,
        wordIndex: mistake.wordIndex,
        wordText: mistake.wordText,
        errorLabel: label,
        colorHex: color,
        spokenText: spokenText,
        expectedText: expectedText,
        detailsText: detailsText,
      ),
    );
  }

  static Future<void> showFromSaved(
    BuildContext context, {
    required TasmeeErrorModel saved,
  }) {
    final l10n = S.of(context);
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final localizedLabel = formatTasmeeRuleLabel(
      saved.errorLabel,
      isArabic,
      l10n,
    );
    final displaySpoken = phoneticToReadableArabic(saved.spokenText);

    return showDialog<void>(
      context: context,
      builder: (_) => TasmeeWordErrorDialog(
        surah: saved.surah,
        verse: saved.verse,
        wordIndex: saved.wordIndex,
        wordText: saved.wordText,
        errorLabel: localizedLabel,
        colorHex: saved.color,
        spokenText: displaySpoken.isEmpty ? null : displaySpoken,
        expectedText: saved.wordText,
        detailsText: saved.detailsText,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final accent = Color(colorHex);
    final surahName = isArabic
        ? getSurahNameArabic(surah)
        : getSurahName(surah);
    final id = errorId(surah, verse, wordIndex);
    final isAlreadySaved = HiveHelper.errorsBox.containsKey(id);

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 380),
        child: GlassSurface(
          radius: 26,
          blurSigma: 8,
          tintOpacity: 1.05,
          useGradient: false,
          accentColor: accent,
          padding: const EdgeInsets.all(18),
          child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: accent.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(11),
                        ),
                        child: Icon(
                          Icons.warning_amber_rounded,
                          color: accent,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.wordErrorDialogTitle,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              '${l10n.surahName(surahName)} • ${l10n.ayahNumber(verse)}',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close_rounded, size: 20),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: accent.withValues(alpha: 0.25)),
                    ),
                    child: Column(
                      children: [
                        Text(
                          wordText,
                          textDirection: TextDirection.rtl,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: accent.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            errorLabel,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: accent,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (detailsText != null && detailsText!.trim().isNotEmpty) ...[
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: scheme.surfaceContainerHighest.withValues(
                          alpha: 0.45,
                        ),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: scheme.outlineVariant.withValues(alpha: 0.45),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.info_outline_rounded,
                                size: 15,
                                color: accent,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                l10n.errorDetailsLabel,
                                style: theme.textTheme.labelMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: scheme.onSurface,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            detailsText!,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                              height: 1.45,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                  Row(
                    children: [
                      Expanded(
                        child: _PronunciationBox(
                          label: l10n.yourRecitationLabel,
                          value: () {
                            final formatted =
                                phoneticToReadableArabic(spokenText);
                            return formatted.isNotEmpty
                                ? formatted
                                : l10n.notRecitedLabel;
                          }(),
                          color: accent,
                          icon: Icons.record_voice_over_outlined,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _PronunciationBox(
                          label: l10n.correctPronunciationLabel,
                          value: wordText,
                          color: const Color(0xFF10B981),
                          icon: Icons.check_circle_outline_rounded,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: isAlreadySaved ? scheme.error : accent,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: () async {
                      if (isAlreadySaved) {
                        await HiveHelper.deleteError(id);
                        if (context.mounted) {
                          Navigator.pop(context);
                          ShowMessage.success(l10n.errorDeletedMessage);
                        }
                      } else {
                        await HiveHelper.addError(
                          TasmeeErrorModel(
                            id: id,
                            surah: surah,
                            verse: verse,
                            wordIndex: wordIndex,
                            wordText: wordText,
                            errorLabel: errorLabel,
                            color: colorHex,
                            spokenText: spokenText,
                            expectedText: expectedText,
                            detailsText: detailsText,
                          ),
                        );
                        if (context.mounted) {
                          Navigator.pop(context);
                          ShowMessage.success(l10n.errorSavedMessage);
                        }
                      }
                    },
                    icon: Icon(
                      isAlreadySaved
                          ? Icons.delete_outline_rounded
                          : Icons.bookmark_add_outlined,
                    ),
                    label: Text(
                      isAlreadySaved
                          ? l10n.deleteAction
                          : l10n.saveErrorAction,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
  }
}

class _PronunciationBox extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final IconData icon;

  const _PronunciationBox({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final textColor = isDark
        ? Color.lerp(color, Colors.white, 0.25) ?? color
        : Color.lerp(color, Colors.black, 0.35) ?? color;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: Color.alphaBlend(
          color.withValues(alpha: isDark ? 0.14 : 0.10),
          scheme.surface.withValues(alpha: isDark ? 0.55 : 0.85),
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.38)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 14, color: textColor),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: textColor,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            value,
            textDirection: TextDirection.rtl,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

