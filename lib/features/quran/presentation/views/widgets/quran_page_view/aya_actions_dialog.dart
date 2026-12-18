import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:halaqa/core/theme/theme.dart';
import 'package:halaqa/generated/l10n.dart';
import 'package:qcf_quran_plus/qcf_quran_plus.dart';

/// Compact frosted-glass context menu positioned near the long-pressed ayah.
class AyahActionsDialog extends StatelessWidget {
  final int surah;
  final int verse;
  final bool hasNote;

  final VoidCallback? onPlayAudio;
  final VoidCallback? onTasmee;
  final VoidCallback? onTafsir;
  final VoidCallback? onTadabour;
  final VoidCallback? onCopy;
  final VoidCallback? onBookmark;

  const AyahActionsDialog({
    super.key,
    required this.surah,
    required this.verse,
    this.hasNote = false,
    this.onPlayAudio,
    this.onTasmee,
    this.onTafsir,
    this.onTadabour,
    this.onCopy,
    this.onBookmark,
  });

  static Future<void> show({
    required BuildContext context,
    required int surah,
    required int verse,
    required Offset position,
    bool hasNote = false,
    VoidCallback? onPlayAudio,
    VoidCallback? onTasmee,
    VoidCallback? onTafsir,
    VoidCallback? onTadabour,
    VoidCallback? onCopy,
    VoidCallback? onBookmark,
  }) {
    return showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Ayah Actions',
      barrierColor: Colors.black26,
      transitionDuration: const Duration(milliseconds: 180),
      pageBuilder: (context, animation, secondaryAnimation) {
        final padding = MediaQuery.paddingOf(context);

        return CustomSingleChildLayout(
          delegate: _DialogPositionDelegate(
            position: position,
            margin: EdgeInsets.fromLTRB(
              padding.left + 12,
              padding.top + 12,
              padding.right + 12,
              padding.bottom + 12,
            ),
          ),
          child: AyahActionsDialog(
            surah: surah,
            verse: verse,
            hasNote: hasNote,
            onPlayAudio: onPlayAudio,
            onTasmee: onTasmee,
            onTafsir: onTafsir,
            onTadabour: onTadabour,
            onCopy: onCopy,
            onBookmark: onBookmark,
          ),
        );
      },
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutBack,
        );
        return FadeTransition(
          opacity: animation,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.92, end: 1.0).animate(curved),
            child: child,
          ),
        );
      },
    );
  }

  void _handleAction(BuildContext context, VoidCallback? callback) {
    Navigator.pop(context);
    callback?.call();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final s = S.of(context);
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final isPhone = MediaQuery.sizeOf(context).width < 520;

    final surahName = isArabic
        ? getSurahNameArabic(surah)
        : getSurahName(surah);
    final dialogWidth = isPhone ? 228.0 : 258.0;

    return Material(
      color: Colors.transparent,
      child: SizedBox(
        width: dialogWidth,
        child: GlassSurface(
          radius: 24,
          blurSigma: 8,
          tintOpacity: 1.0,
          child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Compact Header
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: isPhone ? 9 : 11,
                      ),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            scheme.primary.withValues(alpha: 0.15),
                            scheme.primary.withValues(alpha: 0.04),
                          ],
                        ),
                        border: Border(
                          bottom: BorderSide(
                            color: scheme.onSurface.withValues(alpha: 0.08),
                          ),
                        ),
                      ),
                      child: Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: scheme.primary.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Text(
                            '${s.surahName(surahName)} • ${s.ayahNumber(verse)}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: scheme.primary,
                              fontWeight: FontWeight.w700,
                              fontSize: isPhone ? 11.5 : 12.5,
                            ),
                          ),
                        ),
                      ),
                    ),

                    // Actions
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: isPhone ? 4 : 6,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _ActionTile(
                            icon: Icons.play_circle_outline_rounded,
                            accentColor: scheme.primary,
                            title: s.playRecitation,
                            compact: isPhone,
                            onTap: () => _handleAction(context, onPlayAudio),
                          ),
                          _ActionTile(
                            icon: Icons.mic_none_rounded,
                            accentColor: scheme.primary,
                            title: s.recitation,
                            compact: isPhone,
                            onTap: () => _handleAction(context, onTasmee),
                          ),
                          _ActionTile(
                            icon: Icons.menu_book_outlined,
                            accentColor: scheme.secondary,
                            title: s.tafsirAndTranslation,
                            compact: isPhone,
                            onTap: () => _handleAction(context, onTafsir),
                          ),
                          _ActionTile(
                            icon: Icons.lightbulb_outline_rounded,
                            accentColor: scheme.tertiary,
                            title: s.tadabburAndAction,
                            compact: isPhone,
                            onTap: () => _handleAction(context, onTadabour),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            child: Divider(
                              height: 1,
                              color: scheme.onSurface.withValues(alpha: 0.08),
                            ),
                          ),
                          _ActionTile(
                            icon: Icons.copy_outlined,
                            accentColor: scheme.onSurfaceVariant,
                            title: s.copyAyah,
                            compact: isPhone,
                            onTap: () => _handleAction(context, onCopy),
                          ),
                          _ActionTile(
                            icon: hasNote
                                ? Icons.bookmark_rounded
                                : Icons.bookmark_add_outlined,
                            accentColor: scheme.primary,
                            title: hasNote
                                ? s.viewEditNoteAction
                                : s.addNoteAction,
                            compact: isPhone,
                            onTap: () => _handleAction(context, onBookmark),
                          ),
                        ],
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

class _ActionTile extends StatelessWidget {
  final IconData icon;
  final Color accentColor;
  final String title;
  final bool compact;
  final VoidCallback onTap;

  const _ActionTile({
    required this.icon,
    required this.accentColor,
    required this.title,
    required this.compact,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 8 : 10,
            vertical: compact ? 5 : 7,
          ),
          child: Row(
            children: [
              Container(
                width: compact ? 28 : 32,
                height: compact ? 28 : 32,
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(icon, size: compact ? 16 : 18, color: accentColor),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontSize: compact ? 12.5 : 13.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                size: compact ? 16 : 18,
                color: scheme.onSurface.withValues(alpha: 0.36),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DialogPositionDelegate extends SingleChildLayoutDelegate {
  final Offset position;
  final EdgeInsets margin;

  _DialogPositionDelegate({
    required this.position,
    required this.margin,
  });

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) {
    return BoxConstraints(
      maxWidth: math.max(
        0,
        math.min(260, constraints.maxWidth - margin.horizontal),
      ),
      maxHeight: math.max(0, constraints.maxHeight - margin.vertical),
    );
  }

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final maxLeft = math.max(
      margin.left,
      size.width - childSize.width - margin.right,
    );

    final left = (position.dx - childSize.width / 2)
        .clamp(margin.left, maxLeft)
        .toDouble();

    final maxTop = math.max(
      margin.top,
      size.height - childSize.height - margin.bottom,
    );

    const clearance = 24.0;
    final spaceBelow = size.height - margin.bottom - position.dy;
    final spaceAbove = position.dy - margin.top;

    final double preferredTop;
    if (spaceBelow >= childSize.height + clearance) {
      preferredTop = position.dy + clearance;
    } else if (spaceAbove >= childSize.height + clearance) {
      preferredTop = position.dy - childSize.height - clearance;
    } else {
      preferredTop = spaceBelow >= spaceAbove
          ? position.dy + clearance
          : position.dy - childSize.height - clearance;
    }

    final top = preferredTop.clamp(margin.top, maxTop).toDouble();

    return Offset(left, top);
  }

  @override
  bool shouldRelayout(covariant _DialogPositionDelegate oldDelegate) {
    return oldDelegate.position != position || oldDelegate.margin != margin;
  }
}
