import 'package:flutter/material.dart';
import 'package:halaqa/core/theme/theme.dart';
import 'package:halaqa/features/quran/data/services/quran_tasmee_service.dart';
import 'package:halaqa/generated/l10n.dart';
import 'package:qcf_quran_plus/qcf_quran_plus.dart';

/// Frosted-glass bottom bar shown while live Tasmee' recitation is active,
/// matching Talqeen's `RecitationBottomBar` with Hide/Show Words, Stop,
/// and dynamic Tajweed checking toggle.
class TasmeeActiveBar extends StatelessWidget {
  const TasmeeActiveBar({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

    return ListenableBuilder(
      listenable: QuranTasmeeService.instance,
      builder: (context, _) {
        final tasmee = QuranTasmeeService.instance;
        final s = tasmee.currentSurah;
        final a = tasmee.currentAyah;
        final surahName = s == null
            ? ''
            : (isArabic ? getSurahNameArabic(s) : getSurahName(s));

        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: GlassSurface(
              radius: 32,
              blurSigma: 2,
              padding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 10,
              ),
              child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Live status header
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: tasmee.isPreparing
                                  ? Colors.amber
                                  : Colors.redAccent,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              tasmee.isPreparing
                                  ? l10n.tasmeePreparing
                                  : (s != null && a != null
                                        ? '$surahName • ${l10n.ayahNumber(a)}'
                                        : l10n.tasmeeListening),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.labelMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: scheme.primary,
                              ),
                            ),
                          ),
                          if (tasmee.isRecording) ...[
                            const SizedBox(width: 10),
                            _StatBadge(
                              count: tasmee.correctCount,
                              color: Colors.green,
                            ),
                            if (tasmee.warningCount > 0) ...[
                              const SizedBox(width: 4),
                              _StatBadge(
                                count: tasmee.warningCount,
                                color: Colors.amber.shade700,
                              ),
                            ],
                            if (tasmee.missedCount > 0) ...[
                              const SizedBox(width: 4),
                              _StatBadge(
                                count: tasmee.missedCount,
                                color: Colors.red,
                              ),
                            ],
                          ],
                        ],
                      ),
                      if (tasmee.isPreparing &&
                          tasmee.downloadProgress != null) ...[
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: tasmee.downloadProgress,
                            minHeight: 4,
                          ),
                        ),
                      ],
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: _TasmeeBarButton(
                              icon: tasmee.hideWords
                                  ? Icons.visibility_off_rounded
                                  : Icons.visibility_rounded,
                              label: tasmee.hideWords
                                  ? l10n.showWordsAction
                                  : l10n.hideWordsAction,
                              active: tasmee.hideWords,
                              color: scheme.primary,
                              onTap: tasmee.toggleHideWords,
                            ),
                          ),
                          const SizedBox(width: 8),
                          InkWell(
                            borderRadius: BorderRadius.circular(28),
                            onTap: tasmee.stopTasmee,
                            child: Container(
                              width: 52,
                              height: 52,
                              decoration: BoxDecoration(
                                color: scheme.error.withValues(alpha: 0.14),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: scheme.error.withValues(alpha: 0.45),
                                ),
                              ),
                              child: Icon(
                                Icons.stop_rounded,
                                color: scheme.error,
                                size: 28,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _TasmeeBarButton(
                              icon: tasmee.isTajweedCheck
                                  ? Icons.gavel_rounded
                                  : Icons.gavel_outlined,
                              label: tasmee.isTajweedCheck
                                  ? l10n.tajweedCheckEnabled
                                  : l10n.tajweedCheckDisabled,
                              active: tasmee.isTajweedCheck,
                              color: scheme.primary,
                              onTap: tasmee.toggleTajweedCheck,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
      },
    );
  }
}

class _TasmeeBarButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final Color color;
  final VoidCallback onTap;

  const _TasmeeBarButton({
    required this.icon,
    required this.label,
    required this.active,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      borderRadius: BorderRadius.circular(24),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: AppGlassStyle.pillDecoration(
          context,
          active: active,
          accentColor: color,
          radius: 24,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 18,
              color: active ? color : scheme.onSurfaceVariant,
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: active ? color : scheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatBadge extends StatelessWidget {
  final int count;
  final Color color;

  const _StatBadge({required this.count, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        '$count',
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w800,
          color: color,
        ),
      ),
    );
  }
}

