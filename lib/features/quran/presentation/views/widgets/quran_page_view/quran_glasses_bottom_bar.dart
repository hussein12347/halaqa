import 'package:flutter/material.dart';
import 'package:halaqa/core/theme/theme.dart';
import 'package:halaqa/features/quran/data/models/reciter_model.dart';
import 'package:halaqa/features/quran/data/services/quran_tasmee_service.dart';
import 'package:halaqa/features/quran/data/services/talqeen_audio_player.dart';
import 'package:halaqa/features/quran/data/services/talqeen_audio_utils.dart';
import 'package:halaqa/features/quran/presentation/views/widgets/quran_page_view/audio_playback_config_sheet.dart';
import 'package:halaqa/features/quran/presentation/views/widgets/quran_page_view/tasmee_config_dialog.dart';
import 'package:halaqa/generated/l10n.dart';

/// Frosted-glass floating bottom bar for Quran reading controls:
/// Tasmee', Play/Pause, Reciter selector, and Stop recitation.
class QuranGlassesBottomBar extends StatelessWidget {
  final int currentPageNumber;

  const QuranGlassesBottomBar({
    super.key,
    required this.currentPageNumber,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

    return ListenableBuilder(
      listenable: TalqeenAudioPlayer.instance,
      builder: (context, _) {
        final audio = TalqeenAudioPlayer.instance;

        return LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final isCompact = width < 400;
            final showReciterName = width >= 380;

            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: GlassSurface(
                  radius: 28,
                  blurSigma: 2,
                  padding: EdgeInsets.symmetric(
                    horizontal: isCompact ? 8 : 10,
                    vertical: 7,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _RecitationButton(
                        title: S.of(context).recitation,
                        onPressed: () =>
                            _startTasmeeFromPage(context, audio),
                      ),
                      _GlassDivider(
                        scheme: scheme,
                        margin: isCompact ? 6 : 10,
                      ),
                      _PlayPauseButton(
                        audio: audio,
                        currentPageNumber: currentPageNumber,
                        isArabic: isArabic,
                      ),
                      SizedBox(width: isCompact ? 6 : 8),
                      Flexible(
                        child: _ReciterDropdownChip(
                          selected: audio.selectedReciter,
                          isArabic: isArabic,
                          showName: showReciterName,
                          onSelected: audio.setReciter,
                        ),
                      ),
                      if (audio.hasActiveSession) ...[
                        _GlassDivider(
                          scheme: scheme,
                          margin: isCompact ? 6 : 10,
                        ),
                        _StopRecitationButton(
                          audio: audio,
                          isArabic: isArabic,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _startTasmeeFromPage(
    BuildContext context,
    TalqeenAudioPlayer audio,
  ) async {
    final config = await TasmeeConfigDialog.show(
      context,
      currentPageNumber: currentPageNumber,
    );
    if (config == null) return;
    if (audio.hasActiveSession) {
      await audio.stop();
    }
    await QuranTasmeeService.instance.startTasmee(
      startSurah: config.startSurah,
      startAyah: config.startAyah,
      endSurah: config.endSurah,
      endAyah: config.endAyah,
      hideWords: config.hideWords,
      tajweedCheck: config.tajweedCheck,
    );
  }
}

class _RecitationButton extends StatelessWidget {
  final String title;
  final VoidCallback onPressed;

  const _RecitationButton({
    required this.title,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onPressed,
        child: Ink(
          height: 40,
          padding: const EdgeInsets.symmetric(horizontal: 11),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            color: scheme.primary.withValues(alpha: isDark ? 0.20 : 0.11),
            border: Border.all(
              color: scheme.primary.withValues(alpha: 0.32),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.mic_rounded, size: 18, color: scheme.primary),
              const SizedBox(width: 5),
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: scheme.primary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PlayPauseButton extends StatelessWidget {
  final TalqeenAudioPlayer audio;
  final int currentPageNumber;
  final bool isArabic;

  const _PlayPauseButton({
    required this.audio,
    required this.currentPageNumber,
    required this.isArabic,
  });

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final scheme = Theme.of(context).colorScheme;
    final hasSession = audio.hasActiveSession;
    final isPlaying = audio.isPlaying;
    final isLoading = audio.isLoading;

    return Tooltip(
      message: hasSession
          ? (isPlaying ? s.pauseHoldSettings : s.resumeHoldSettings)
          : s.playRecitation,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: () {
            if (!hasSession) {
              AudioPlaybackConfigSheet.show(
                context,
                currentPageNumber: currentPageNumber,
              );
            } else if (isPlaying) {
              audio.pause();
            } else {
              audio.resume();
            }
          },
          onLongPress: () => AudioPlaybackConfigSheet.show(
            context,
            currentPageNumber: currentPageNumber,
          ),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  scheme.primary,
                  scheme.primary.withValues(alpha: 0.80),
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: scheme.primary.withValues(alpha: 0.35),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: isLoading
                ? Padding(
                    padding: const EdgeInsets.all(10),
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: scheme.onPrimary,
                    ),
                  )
                : Icon(
                    hasSession && isPlaying
                        ? Icons.pause_rounded
                        : Icons.play_arrow_rounded,
                    color: scheme.onPrimary,
                    size: 22,
                  ),
          ),
        ),
      ),
    );
  }
}

class _ReciterDropdownChip extends StatelessWidget {
  final ReciterModel selected;
  final bool isArabic;
  final bool showName;
  final Future<void> Function(ReciterModel) onSelected;

  const _ReciterDropdownChip({
    required this.selected,
    required this.isArabic,
    required this.showName,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return PopupMenuButton<ReciterModel>(
      tooltip: S.of(context).selectReciter,
      initialValue: selected,
      position: PopupMenuPosition.over,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      constraints: const BoxConstraints(maxHeight: 380, minWidth: 240),
      onSelected: onSelected,
      itemBuilder: (context) {
        return TalqeenAudioUtils.reciters.map((r) {
          final isCurrent = r.id == selected.id;
          return PopupMenuItem<ReciterModel>(
            value: r,
            child: Row(
              children: [
                CircleAvatar(
                  radius: 17,
                  backgroundImage: AssetImage(r.imageAsset),
                  backgroundColor: scheme.primary.withValues(alpha: 0.14),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        r.localizedName(isArabic),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight:
                              isCurrent ? FontWeight.w700 : FontWeight.w500,
                          color: isCurrent ? scheme.primary : scheme.onSurface,
                        ),
                      ),
                      Text(
                        r.localizedMushafType(isArabic),
                        style: TextStyle(
                          fontSize: 11,
                          color: scheme.onSurface.withValues(alpha: 0.65),
                        ),
                      ),
                    ],
                  ),
                ),
                if (isCurrent)
                  Icon(Icons.check_rounded, size: 18, color: scheme.primary),
              ],
            ),
          );
        }).toList();
      },
      child: Container(
        height: 40,
        padding: EdgeInsets.symmetric(
          horizontal: showName ? 8 : 4,
        ),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          color: scheme.primary.withValues(alpha: 0.10),
          border: Border.all(
            color: scheme.primary.withValues(alpha: 0.24),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 15,
              backgroundImage: AssetImage(selected.imageAsset),
              backgroundColor: scheme.primary.withValues(alpha: 0.18),
            ),
            if (showName) ...[
              const SizedBox(width: 6),
              Flexible(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 110),
                  child: Text(
                    selected.localizedName(isArabic),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: scheme.onSurface,
                    ),
                  ),
                ),
              ),
            ],
            const SizedBox(width: 2),
            Icon(
              Icons.keyboard_arrow_up_rounded,
              size: 16,
              color: scheme.onSurface.withValues(alpha: 0.72),
            ),
          ],
        ),
      ),
    );
  }
}

class _StopRecitationButton extends StatelessWidget {
  final TalqeenAudioPlayer audio;
  final bool isArabic;

  const _StopRecitationButton({
    required this.audio,
    required this.isArabic,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final active = audio.hasActiveSession;

    return Tooltip(
      message: S.of(context).stopRecitation,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: active ? audio.stop : null,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              color: active
                  ? scheme.error.withValues(alpha: 0.16)
                  : scheme.onSurface.withValues(alpha: 0.05),
              border: Border.all(
                color: active
                    ? scheme.error.withValues(alpha: 0.45)
                    : scheme.onSurface.withValues(alpha: 0.10),
              ),
            ),
            child: Icon(
              Icons.stop_rounded,
              size: 22,
              color: active
                  ? scheme.error
                  : scheme.onSurface.withValues(alpha: 0.35),
            ),
          ),
        ),
      ),
    );
  }
}

class _GlassDivider extends StatelessWidget {
  final ColorScheme scheme;
  final double margin;

  const _GlassDivider({required this.scheme, this.margin = 10});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 24,
      margin: EdgeInsets.symmetric(horizontal: margin),
      color: scheme.onSurface.withValues(alpha: 0.14),
    );
  }
}
