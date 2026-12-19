import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart'
    show RTCVideoView, RTCVideoViewObjectFit;
import 'package:halaqa/core/helpers/show_message.dart';
import 'package:halaqa/core/theme/theme.dart';
import 'package:halaqa/features/meeting/data/models/meeting_models.dart';
import 'package:halaqa/features/meeting/data/services/p2p_meeting_service.dart';
import 'package:halaqa/features/meeting/presentation/manger/quran_meeting_feature.dart';
import 'package:halaqa/features/meeting/presentation/widgets/interactive_html_board.dart';
import 'package:halaqa/features/meeting/presentation/widgets/interactive_mushaf_board.dart';
import 'package:halaqa/features/meeting/presentation/widgets/interactive_pdf_board.dart';
import 'package:halaqa/features/meeting/presentation/widgets/teacher_assistant_sheet.dart';
import 'package:halaqa/features/quran/data/services/quran_tasmee_service.dart';
import 'package:halaqa/features/quran/presentation/views/widgets/quran_page_view/tasmee_report_dialog.dart';
import 'package:halaqa/generated/l10n.dart';
import 'package:p2p_rooms/meeting_ui.dart';
import 'package:p2p_rooms/p2p_rooms.dart' show ParticipantInfo;

/// Live P2P meeting room with short-link sharing, Teacher Quran Tools
/// (Interactive Mushaf Board, PDF/HTML Sharing, Student Recitation Tracker &
/// Notes), and persistent camera strip across all stages.
class MeetingView extends StatefulWidget {
  const MeetingView({super.key, required this.meeting});

  final MeetingSessionInfo meeting;

  @override
  State<MeetingView> createState() => _MeetingViewState();
}

class _MeetingViewState extends State<MeetingView> {
  static const _platformChannel =
      MethodChannel('com.example.halaqa/meeting_platform');

  MeetingRoomController? _controller;
  late final QuranMeetingFeature _quran = QuranMeetingFeature(
    meeting: widget.meeting,
  );
  final TextEditingController _nameController = TextEditingController();
  final QuranTasmeeService _tasmee = QuranTasmeeService.instance;

  bool _micEnabled = true;
  bool _cameraEnabled = false;

  @override
  void initState() {
    super.initState();
    _tasmee.addListener(_onTasmeeChanged);
  }

  void _onTasmeeChanged() {
    if (!mounted) return;
    if (!_tasmee.isActive) {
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
  }

  @override
  void dispose() {
    _tasmee.removeListener(_onTasmeeChanged);
    _nameController.dispose();
    _controller?.dispose();
    _quran.dispose();
    super.dispose();
  }

  Future<void> _join() async {
    final l10n = S.of(context);
    final name = _nameController.text.trim().isNotEmpty
        ? _nameController.text.trim()
        : (widget.meeting.isHost ? l10n.hostBadge : l10n.guestBadge);

    if (!kIsWeb && Platform.isAndroid) {
      try {
        await _platformChannel.invokeMethod<bool>('requestMeetingPermissions');
      } catch (_) {}
    }
    if (!mounted) return;

    final controller = MeetingRoomController(
      connector: P2PMeetingService().connectorFor(widget.meeting),
      expectHost: widget.meeting.isHost,
      chatExtensionId: 'halaqa_meeting_chat',
      extensions: (room) => [_quran.createExtension(room)],
      onScreenShareStarting: () async {
        if (!kIsWeb && Platform.isAndroid) {
          try {
            await _platformChannel.invokeMethod<bool>('startScreenShareService');
          } catch (_) {}
        }
      },
      onScreenShareStopped: () async {
        if (!kIsWeb && Platform.isAndroid) {
          try {
            await _platformChannel.invokeMethod<bool>('stopScreenShareService');
          } catch (_) {}
        }
      },
    );
    _quran.bind(controller);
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
      listenables: [_quran],
      topBarActions: (context, _) => [
        MeetingAction(
          icon: const Icon(Icons.link_rounded, color: Colors.white, size: 20),
          tooltip: l10n.copyLinkAction,
          onPressed: _copyShortLink,
        ),
      ],
      controlActions: (context, room) => [
        if (room.isHost)
          MeetingAction(
            icon: const Icon(
              Icons.menu_book_rounded,
              color: Colors.white,
              size: 20,
            ),
            active: true,
            onPressed: () => showTeacherAssistantMenu(context, _quran),
          ),
      ],
      stageBuilder: (context, _) {
        final canTwoPage = MediaQuery.sizeOf(context).width >= 820;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _quran.reportSelfTwoPageCapability(canTwoPage);
        });
        if (_quran.isHtmlOpen) {
          return MeetingStage(
            child: _StageWithCameras(
              controller: controller,
              child: InteractiveHtmlBoard(feature: _quran),
            ),
            immersive: _quran.isMushafFullScreen,
          );
        }
        if (_quran.isPdfOpen) {
          return MeetingStage(
            child: _StageWithCameras(
              controller: controller,
              child: InteractivePdfBoard(feature: _quran),
            ),
            immersive: _quran.isMushafFullScreen,
          );
        }
        if (_quran.isRecitationStageOpen) {
          return MeetingStage(
            child: _StageWithCameras(
              controller: controller,
              child: TeacherRecitationBoard(feature: _quran),
            ),
            immersive: _quran.isMushafFullScreen,
          );
        }
        if (!_quran.isMushafOpen) return null;
        return MeetingStage(
          child: _StageWithCameras(
            controller: controller,
            child: InteractiveMushafBoard(feature: _quran),
          ),
          immersive: _quran.isMushafFullScreen,
        );
      },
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

/// Wraps any meeting stage (PDF, HTML, Interactive Mushaf, Recitation) with a
/// sleek, draggable floating PiP overlay of active camera feeds so zero screen
/// space is wasted and the stage stays full height.
class _StageWithCameras extends StatefulWidget {
  const _StageWithCameras({
    required this.controller,
    required this.child,
  });

  final MeetingRoomController controller;
  final Widget child;

  @override
  State<_StageWithCameras> createState() => _StageWithCamerasState();
}

class _StageWithCamerasState extends State<_StageWithCameras> {
  final ValueNotifier<Offset?> _pos = ValueNotifier<Offset?>(null);
  bool _collapsed = false;
  double _dragDistance = 0;

  @override
  void dispose() {
    _pos.dispose();
    super.dispose();
  }

  Widget _buildCamCard({
    required ParticipantInfo participant,
    required MeetingRoomController controller,
    required double width,
    required double height,
  }) {
    final renderer = controller.cameraRendererOf(participant.id);
    final rawName = participant.displayName?.trim();
    final name = (rawName != null && rawName.isNotEmpty)
        ? rawName
        : (participant.isSelf ? 'You' : '');
    final micMuted = !participant.audioEnabled;

    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: const Color(0xFF111827),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.18),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.45),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(13),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (renderer != null && renderer.srcObject != null)
              RTCVideoView(
                renderer,
                mirror: participant.isSelf,
                objectFit: RTCVideoViewObjectFit.RTCVideoViewObjectFitCover,
              )
            else
              const Center(
                child: Icon(
                  Icons.videocam_rounded,
                  color: Colors.white54,
                  size: 24,
                ),
              ),
            Positioned(
              left: 6,
              right: 6,
              bottom: 6,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.55),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  if (micMuted) ...[
                    const SizedBox(width: 4),
                    Container(
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.55),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.mic_off_rounded,
                        color: Color(0xFFF87171),
                        size: 11,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    return ListenableBuilder(
      listenable: c,
      builder: (context, _) {
        final active = c.participants
            .where(
              (p) =>
                  p.videoEnabled ||
                  c.cameraRendererOf(p.id)?.srcObject != null,
            )
            .toList();
        if (active.isEmpty) return widget.child;

        final isWide = MediaQuery.sizeOf(context).width >= 760;
        final cardW = isWide ? 176.0 : 108.0;
        final cardH = isWide ? 106.0 : 76.0;
        final maxVisible = isWide ? 3 : 2;
        final shown = active.take(maxVisible).toList();
        final extraCount = active.length - shown.length;

        final overlayContent = _collapsed
            ? Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                decoration: BoxDecoration(
                  color: const Color(0xFF151922).withValues(alpha: 0.90),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.16),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.35),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.videocam_rounded,
                      size: 16,
                      color: Colors.white,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      '${active.length}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (var i = 0; i < shown.length; i++) ...[
                    if (i > 0) const SizedBox(height: 8),
                    Stack(
                      children: [
                        _buildCamCard(
                          participant: shown[i],
                          controller: c,
                          width: cardW,
                          height: cardH,
                        ),
                        if (i == 0)
                          Positioned(
                            top: 4,
                            right: 4,
                            child: InkWell(
                              onTap: () => setState(() => _collapsed = true),
                              borderRadius: BorderRadius.circular(999),
                              child: Container(
                                padding: const EdgeInsets.all(3),
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.55),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.close_fullscreen_rounded,
                                  color: Colors.white,
                                  size: 13,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                  if (extraCount > 0) ...[
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.65),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        '+$extraCount',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ],
              );

        return Stack(
          fit: StackFit.expand,
          children: [
            widget.child,
            Positioned.fill(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final estW = _collapsed ? 64.0 : cardW;
                  final estH = _collapsed
                      ? 36.0
                      : (shown.length * cardH + (shown.length - 1) * 8);
                  final maxX =
                      (constraints.maxWidth - estW - 12).clamp(12.0, 9999.0);
                  final maxY =
                      (constraints.maxHeight - estH - 12).clamp(12.0, 9999.0);
                  final initial = Offset(maxX, maxY);

                  return ValueListenableBuilder<Offset?>(
                    valueListenable: _pos,
                    child: overlayContent,
                    builder: (context, value, cachedOverlay) {
                      final cur = value ?? initial;
                      final left = cur.dx.clamp(12.0, maxX);
                      final top = cur.dy.clamp(12.0, maxY);
                      return Stack(
                        children: [
                          Positioned(
                            left: left,
                            top: top,
                            child: Listener(
                              behavior: HitTestBehavior.opaque,
                              onPointerDown: (_) {
                                _dragDistance = 0;
                                _pos.value ??= Offset(left, top);
                              },
                              onPointerMove: (e) {
                                _dragDistance += e.delta.distance;
                                final p = _pos.value ?? Offset(left, top);
                                _pos.value = Offset(
                                  (p.dx + e.delta.dx).clamp(12.0, maxX),
                                  (p.dy + e.delta.dy).clamp(12.0, maxY),
                                );
                              },
                              onPointerUp: (_) {
                                if (_collapsed && _dragDistance < 6.0) {
                                  setState(() => _collapsed = false);
                                }
                              },
                              child: cachedOverlay!,
                            ),
                          ),
                        ],
                      );
                    },
                  );
                },
              ),
            ),
          ],
        );
      },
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
