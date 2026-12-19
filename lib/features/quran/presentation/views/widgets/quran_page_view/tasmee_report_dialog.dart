import 'package:flutter/material.dart';
import 'package:halaqa/core/helpers/hive_helper.dart';
import 'package:halaqa/core/helpers/show_message.dart';
import 'package:halaqa/core/theme/theme.dart';
import 'package:halaqa/features/quran/data/models/tasmee_error_model.dart';
import 'package:halaqa/features/quran/data/services/quran_tasmee_service.dart';
import 'package:halaqa/features/quran/presentation/views/widgets/quran_page_view/tasmee_word_error_dialog.dart';
import 'package:halaqa/generated/l10n.dart';
import 'package:qcf_quran_plus/qcf_quran_plus.dart';
import 'package:quran_tarteel/quran_tarteel.dart';

/// Polished frosted-glass summary report shown after a Tasmee' session ends.
class TasmeeReportDialog extends StatelessWidget {
  final TasmeeReportSummary report;
  final VoidCallback? onRetry;

  const TasmeeReportDialog({super.key, required this.report, this.onRetry});

  static Future<void> show(
    BuildContext context, {
    required TasmeeReportSummary report,
    VoidCallback? onRetry,
  }) {
    return showDialog<void>(
      context: context,
      builder: (_) => TasmeeReportDialog(report: report, onRetry: onRetry),
    );
  }

  String _formatDuration(Duration d) {
    final mins = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final secs = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  String _formatRuleLabel(String? raw, bool isArabic, S l10n) {
    if (raw == null || raw.isEmpty) return l10n.tasmeeTajweedWarnings;
    final lower = raw.toLowerCase();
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

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

    final pct = (report.accuracy * 100).round();
    final accuracyColor = pct >= 85
        ? Colors.green
        : (pct >= 60 ? Colors.amber.shade700 : scheme.error);
    final startSurahName = isArabic
        ? getSurahNameArabic(report.startSurah)
        : getSurahName(report.startSurah);
    final endSurahName = isArabic
        ? getSurahNameArabic(report.endSurah)
        : getSurahName(report.endSurah);

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 20),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 520,
          maxHeight: MediaQuery.sizeOf(context).height * 0.88,
        ),
        child: GlassSurface(
          radius: 28,
          blurSigma: 10,
          tintOpacity: 1.35,
          useGradient: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
              Container(
                padding: const EdgeInsets.fromLTRB(18, 14, 10, 14),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      scheme.primary.withValues(alpha: 0.16),
                      scheme.primary.withValues(alpha: 0.04),
                    ],
                  ),
                  border: Border(
                    bottom: BorderSide(
                      color: scheme.onSurface.withValues(alpha: 0.08),
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: scheme.primary.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(13),
                      ),
                      child: Icon(
                        Icons.assessment_rounded,
                        color: scheme.primary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.tasmeeReportTitle,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '$startSurahName (${report.startAyah}) → $endSurahName (${report.endAyah})',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),

              // Scrollable Body
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(18, 16, 18, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Accuracy + Duration Hero Card
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              accuracyColor.withValues(alpha: 0.12),
                              scheme.primary.withValues(alpha: 0.05),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: accuracyColor.withValues(alpha: 0.25),
                          ),
                        ),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 78,
                              height: 78,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  SizedBox.expand(
                                    child: CircularProgressIndicator(
                                      value: report.accuracy,
                                      strokeWidth: 6.5,
                                      strokeCap: StrokeCap.round,
                                      color: accuracyColor,
                                      backgroundColor: accuracyColor.withValues(
                                        alpha: 0.16,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    '$pct%',
                                    style: theme.textTheme.titleMedium
                                        ?.copyWith(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w800,
                                          color: accuracyColor,
                                        ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    l10n.tasmeeAccuracy,
                                    style: theme.textTheme.titleMedium
                                        ?.copyWith(fontWeight: FontWeight.w800),
                                  ),
                                  const SizedBox(height: 6),
                                  Wrap(
                                    spacing: 10,
                                    runSpacing: 4,
                                    children: [
                                      _MetaPill(
                                        icon: Icons.timer_outlined,
                                        label: _formatDuration(report.duration),
                                      ),
                                      _MetaPill(
                                        icon: Icons.format_list_numbered,
                                        label: '${report.totalEvaluated}',
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),

                      // 3 Stat Cards
                      Row(
                        children: [
                          Expanded(
                            child: _ReportStatCard(
                              label: l10n.tasmeeCorrectWords,
                              count: report.correctCount,
                              color: Colors.green,
                              icon: Icons.check_circle_outline_rounded,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _ReportStatCard(
                              label: l10n.tasmeeTajweedWarnings,
                              count: report.warningCount,
                              color: Colors.amber.shade700,
                              icon: Icons.warning_amber_rounded,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _ReportStatCard(
                              label: l10n.tasmeeMissedWords,
                              count: report.missedCount,
                              color: Colors.red,
                              icon: Icons.highlight_off_rounded,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      Text(
                        l10n.tasmeeMistakesSection,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),

                      if (report.mistakes.isEmpty)
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.green.withValues(alpha: 0.10),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: Colors.green.withValues(alpha: 0.25),
                            ),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.verified_rounded,
                                color: Colors.green,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  l10n.tasmeeNoMistakes,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )
                      else
                        ...report.mistakes.take(25).map((m) {
                          final isSkipped =
                              m.verdict == WordEvaluationVerdict.skipped;
                          final accent = isSkipped
                              ? Colors.red
                              : Colors.amber.shade700;
                          final sName = isArabic
                              ? getSurahNameArabic(m.surah)
                              : getSurahName(m.surah);
                          final tagText = isSkipped
                              ? l10n.tasmeeSkippedWordLabel
                              : _formatRuleLabel(m.ruleName, isArabic, l10n);

                          return Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: scheme.surfaceContainerLow,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: accent.withValues(alpha: 0.30),
                              ),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 9,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: accent.withValues(alpha: 0.14),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    '$sName • ${m.ayah}',
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                      color: accent,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    m.wordText.isNotEmpty
                                        ? m.wordText
                                        : '#${m.wordIndex + 1}',
                                    textDirection: TextDirection.rtl,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 17,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 9,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: accent.withValues(alpha: 0.10),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    tagText,
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      color: accent,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                    ],
                  ),
                ),
              ),

              // Pinned Footer Actions
              Container(
                padding: const EdgeInsets.fromLTRB(18, 10, 18, 16),
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(
                      color: scheme.onSurface.withValues(alpha: 0.08),
                    ),
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (report.mistakes.isNotEmpty) ...[
                      FilledButton.tonalIcon(
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        onPressed: () async {
                          final models = report.mistakes.map((m) {
                            final isSkipped =
                                m.verdict == WordEvaluationVerdict.skipped;
                            return TasmeeErrorModel(
                              id: TasmeeWordErrorDialog.errorId(
                                m.surah,
                                m.ayah,
                                m.wordIndex,
                              ),
                              surah: m.surah,
                              verse: m.ayah,
                              wordIndex: m.wordIndex,
                              wordText: m.wordText,
                              errorLabel: isSkipped
                                  ? l10n.tasmeeSkippedWordLabel
                                  : formatTasmeeRuleLabel(
                                      m.ruleName,
                                      isArabic,
                                      l10n,
                                    ),
                              color: isSkipped ? 0xFFEF4444 : 0xFFF59E0B,
                              spokenText: resolveMistakeSpokenText(m),
                              expectedText: resolveMistakeExpectedText(m),
                              detailsText: formatTasmeeMistakeDetails(
                                m,
                                isArabic,
                                l10n,
                              ),
                            );
                          }).toList();
                          await HiveHelper.addAllErrors(models);
                          ShowMessage.success(l10n.allErrorsSavedMessage);
                        },
                        icon: const Icon(Icons.bookmark_add_outlined, size: 19),
                        label: Text(l10n.saveAllErrorsAction),
                      ),
                      const SizedBox(height: 8),
                    ],
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 13),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            onPressed: () => Navigator.pop(context),
                            child: Text(l10n.closeAction),
                          ),
                        ),
                        if (onRetry != null) ...[
                          const SizedBox(width: 10),
                          Expanded(
                            child: FilledButton.icon(
                              style: FilledButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 13,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              onPressed: () {
                                Navigator.pop(context);
                                onRetry!();
                              },
                              icon: const Icon(Icons.replay_rounded, size: 19),
                              label: Text(l10n.tasmeeRetryAction),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MetaPill extends StatelessWidget {
  final IconData icon;
  final String label;

  const _MetaPill({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: scheme.surface.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: scheme.onSurfaceVariant),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _ReportStatCard extends StatelessWidget {
  final String label;
  final int count;
  final Color color;
  final IconData icon;

  const _ReportStatCard({
    required this.label,
    required this.count,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final textColor = isDark
        ? (Color.lerp(color, Colors.white, 0.25) ?? color)
        : (Color.lerp(color, Colors.black, 0.32) ?? color);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      decoration: BoxDecoration(
        color: Color.alphaBlend(
          color.withValues(alpha: isDark ? 0.14 : 0.10),
          scheme.surface.withValues(alpha: isDark ? 0.55 : 0.85),
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color.withValues(alpha: 0.32)),
      ),
      child: Column(
        children: [
          Icon(icon, size: 20, color: textColor),
          const SizedBox(height: 5),
          Text(
            '$count',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w800,
              color: textColor,
            ),
          ),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }
}
