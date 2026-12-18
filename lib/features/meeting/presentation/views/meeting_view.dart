import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:halaqa/core/helpers/show_message.dart';
import 'package:halaqa/core/theme/theme.dart';
import 'package:halaqa/features/meeting/data/models/meeting_models.dart';
import 'package:halaqa/features/meeting/data/services/p2p_meeting_service.dart';
import 'package:halaqa/features/quran/data/services/quran_tasmee_service.dart';
import 'package:halaqa/features/quran/presentation/views/widgets/quran_page_view/tasmee_active_bar.dart';
import 'package:halaqa/features/quran/presentation/views/widgets/quran_page_view/tasmee_config_dialog.dart';
import 'package:halaqa/features/quran/presentation/views/widgets/quran_page_view/tasmee_report_dialog.dart';
import 'package:halaqa/features/quran/presentation/views/widgets/quran_page_view/tasmee_word_error_dialog.dart';
import 'package:halaqa/generated/l10n.dart';
import 'package:p2p_rooms/meeting_ui.dart';
import 'package:qcf_quran_plus/qcf_quran_plus.dart';

/// Live P2P meeting room with short-link sharing and integrated Mushaf + Tasmee'.
class MeetingView extends StatefulWidget {
  const MeetingView({super.key, required this.meeting});

  final MeetingSessionInfo meeting;

  @override
  State<MeetingView> createState() => _MeetingViewState();
}

class _MeetingViewState extends State<MeetingView> {
  MeetingRoomController? _controller;
  final TextEditingController _nameController = TextEditingController();
  final PageController _mushafController = PageController();
  final QuranTasmeeService _tasmee = QuranTasmeeService.instance;

  bool _micEnabled = true;
  bool _cameraEnabled = false;
  bool _isMushafOpen = false;
  int _currentPage = 1;
  int? _lastTasmeePage;

  @override
  void initState() {
    super.initState();
    _tasmee.addListener(_onTasmeeChanged);
  }

  void _onTasmeeChanged() {
    if (!mounted) return;
    if (_tasmee.isActive &&
        _tasmee.currentSurah != null &&
        _tasmee.currentAyah != null) {
      final page = getPageNumber(_tasmee.currentSurah!, _tasmee.currentAyah!);
      if (page != _lastTasmeePage && _mushafController.hasClients) {
        _lastTasmeePage = page;
        _mushafController.animateToPage(
          page - 1,
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOutCubic,
        );
      }
    } else if (!_tasmee.isActive) {
      _lastTasmeePage = null;
      final report = _tasmee.consumePendingReport();
      if (report != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          TasmeeReportDialog.show(
            context,
            report: report,
            onRetry: () {
              _tasmee.startTasmee(
                startSurah: report.startSurah,
                startAyah: report.startAyah,
                endSurah: report.endSurah,
                endAyah: report.endAyah,
                hideWords: _tasmee.hideWords,
                tajweedCheck: _tasmee.isTajweedCheck,
              );
            },
          );
        });
      }
    }
    setState(() {});
  }

  @override
  void dispose() {
    _tasmee.removeListener(_onTasmeeChanged);
    _nameController.dispose();
    _mushafController.dispose();
    _controller?.dispose();
    super.dispose();
  }

  void _join() {
    final l10n = S.of(context);
    final name = _nameController.text.trim().isNotEmpty
        ? _nameController.text.trim()
        : (widget.meeting.isHost ? l10n.hostBadge : l10n.guestBadge);

    final controller = MeetingRoomController(
      connector: P2PMeetingService().connectorFor(widget.meeting),
      expectHost: widget.meeting.isHost,
      chatExtensionId: 'halaqa_meeting_chat',
    );
    setState(() => _controller = controller);
    unawaited(
      controller.join(
        displayName: name,
        audioEnabled: _micEnabled,
        videoEnabled: _cameraEnabled,
      ),
    );
  }

  Future<void> _copyShortLink() async {
    final l10n = S.of(context);
    await Clipboard.setData(ClipboardData(text: widget.meeting.shortLink));
    ShowMessage.success(l10n.shortLinkCopied);
  }

  Future<void> _openTasmeeSetup() async {
    final config = await TasmeeConfigDialog.show(
      context,
      currentPageNumber: _currentPage,
    );
    if (config == null) return;
    await _tasmee.startTasmee(
      startSurah: config.startSurah,
      startAyah: config.startAyah,
      endSurah: config.endSurah,
      endAyah: config.endAyah,
      hideWords: config.hideWords,
      tajweedCheck: config.tajweedCheck,
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    if (controller == null) {
      return _buildLobby(context);
    }

    final l10n = S.of(context);
    return MeetingRoomView(
      controller: controller,
      title: widget.meeting.title,
      topBarActions: (context, _) => [
        MeetingAction(
          icon: const Icon(Icons.link_rounded, color: Colors.white, size: 20),
          tooltip: l10n.copyLinkAction,
          onPressed: _copyShortLink,
        ),
      ],
      controlActions: (context, _) => [
        MeetingAction(
          icon: Icon(
            _isMushafOpen ? Icons.menu_book_rounded : Icons.mic_rounded,
            color: Colors.white,
            size: 20,
          ),
          active: _isMushafOpen || _tasmee.isActive,
          onPressed: () {
            setState(() => _isMushafOpen = !_isMushafOpen);
          },
        ),
      ],
      stageBuilder: (context, _) {
        if (!_isMushafOpen && !_tasmee.isActive) return null;
        return MeetingStage(
          child: _buildMushafTasmeeStage(context),
        );
      },
    );
  }

  Widget _buildMushafTasmeeStage(BuildContext context) {
    final l10n = S.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Stack(
      children: [
        QuranPageView(
          pageController: _mushafController,
          isDarkMode: isDark,
          isTajweed: false,
          onPageChanged: (page) {
            setState(() => _currentPage = page);
          },
          onWordTap: (surah, verse, wordIndex, word) {
            final mistake = _tasmee.getEvaluatedWordError(
              surah,
              verse,
              wordIndex,
            );
            if (mistake != null) {
              TasmeeWordErrorDialog.showFromMistake(context, mistake: mistake);
            }
          },
          highlights: const [],
          wordHighlights: _tasmee.buildWordHighlightsForPage(_currentPage),
        ),
        Positioned(
          top: 10,
          left: 12,
          right: 12,
          child: Center(
            child: GlassSurface(
              radius: 22,
              blurSigma: 8,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (!_tasmee.isActive)
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                      ),
                      onPressed: _openTasmeeSetup,
                      icon: const Icon(Icons.mic_rounded, size: 18),
                      label: Text(l10n.startTasmeeNow),
                    )
                  else
                    Text(
                      l10n.tasmeeListening,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: scheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  const SizedBox(width: 8),
                  IconButton(
                    tooltip: l10n.closeMushafAction,
                    onPressed: () => setState(() => _isMushafOpen = false),
                    icon: const Icon(Icons.close_rounded, size: 20),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (_tasmee.isActive)
          const Positioned(
            bottom: 12,
            left: 12,
            right: 12,
            child: TasmeeActiveBar(),
          ),
      ],
    );
  }

  Widget _buildLobby(BuildContext context) {
    final l10n = S.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return AppGlassBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(widget.meeting.title),
          actions: [
            IconButton(
              tooltip: l10n.copyLinkAction,
              onPressed: _copyShortLink,
              icon: const Icon(Icons.link_rounded),
            ),
          ],
        ),
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: GlassSurface(
                radius: 28,
                blurSigma: 10,
                padding: const EdgeInsets.all(22),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          color: scheme.primary.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Icon(
                          Icons.video_call_rounded,
                          size: 32,
                          color: scheme.primary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      widget.meeting.title,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Center(
                      child: InkWell(
                        borderRadius: BorderRadius.circular(20),
                        onTap: _copyShortLink,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: AppGlassStyle.pillDecoration(
                            context,
                            active: true,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.copy_rounded,
                                size: 15,
                                color: scheme.primary,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                widget.meeting.shortCode,
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: scheme.primary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    TextField(
                      controller: _nameController,
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => _join(),
                      decoration: InputDecoration(
                        hintText: l10n.enterDisplayNameHint,
                        prefixIcon: const Icon(Icons.person_outline_rounded),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: _LobbyTogglePill(
                            icon: _micEnabled
                                ? Icons.mic_rounded
                                : Icons.mic_off_rounded,
                            label: l10n.micLabel,
                            active: _micEnabled,
                            onTap: () =>
                                setState(() => _micEnabled = !_micEnabled),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _LobbyTogglePill(
                            icon: _cameraEnabled
                                ? Icons.videocam_rounded
                                : Icons.videocam_off_rounded,
                            label: l10n.cameraLabel,
                            active: _cameraEnabled,
                            onTap: () => setState(
                              () => _cameraEnabled = !_cameraEnabled,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    FilledButton.icon(
                      onPressed: _join,
                      icon: const Icon(Icons.login_rounded),
                      label: Text(l10n.joinRoomAction),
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

class _LobbyTogglePill extends StatelessWidget {
  const _LobbyTogglePill({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        decoration: AppGlassStyle.pillDecoration(
          context,
          active: active,
          radius: 18,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 18,
              color: active ? scheme.primary : scheme.onSurfaceVariant,
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: active ? scheme.primary : scheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
