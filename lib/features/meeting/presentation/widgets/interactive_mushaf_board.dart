import 'package:flutter/material.dart';
import 'package:halaqa/core/theme/theme.dart';
import 'package:halaqa/features/meeting/data/models/mushaf_stroke.dart';
import 'package:halaqa/features/meeting/presentation/manger/quran_meeting_feature.dart';
import 'package:halaqa/features/meeting/presentation/widgets/meeting_board_navigation_dialogs.dart';
import 'package:halaqa/features/meeting/presentation/widgets/mushaf_drawing_canvas.dart';
import 'package:halaqa/generated/l10n.dart';
import 'package:qcf_quran_plus/qcf_quran_plus.dart';

/// Synchronized Interactive Mushaf Board shown inside a live meeting.
/// - Host (Teacher) gets Pen, Highlighter, Color picker, Eraser, Undo, Clear,
///   Tajweed toggle, Fullscreen, and Page Turn controls synced to all students.
/// - Students see the exact page & strokes live in real time.
class InteractiveMushafBoard extends StatefulWidget {
  const InteractiveMushafBoard({super.key, required this.feature});

  final QuranMeetingFeature feature;

  @override
  State<InteractiveMushafBoard> createState() => _InteractiveMushafBoardState();
}

class _InteractiveMushafBoardState extends State<InteractiveMushafBoard> {
  late final PageController _pageController;
  late int _shownPage;
  MushafDrawTool _tool = MushafDrawTool.pen;
  Color _color = const Color(0xFFEF4444);
  bool _isTajweed = true;
  bool _isMinimized = false;
  bool _isPanMode = true;
  Offset _bubbleNorm = const Offset(0.88, 0.84);

  static const _palette = [
    Color(0xFFEF4444),
    Color(0xFFF59E0B),
    Color(0xFF3B82F6),
    Color(0xFF10B981),
    Color(0xFF111827),
  ];

  @override
  void initState() {
    super.initState();
    _shownPage = widget.feature.mushafPage;
    _pageController = PageController(
      initialPage: (_shownPage - 1).clamp(0, totalPagesCount - 1),
    );
    widget.feature.addListener(_onFeatureChanged);
  }

  @override
  void didUpdateWidget(covariant InteractiveMushafBoard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.feature != widget.feature) {
      oldWidget.feature.removeListener(_onFeatureChanged);
      widget.feature.addListener(_onFeatureChanged);
    }
  }

  void _onFeatureChanged() {
    final page = widget.feature.mushafPage;
    if (page == _shownPage) return;
    _shownPage = page;
    if (!widget.feature.isHost && _pageController.hasClients) {
      _pageController.animateToPage(
        (page - 1).clamp(0, totalPagesCount - 1),
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  void dispose() {
    widget.feature.removeListener(_onFeatureChanged);
    _pageController.dispose();
    super.dispose();
  }

  void _goToPage(int page) {
    final clamped = page.clamp(1, totalPagesCount);
    if (_pageController.hasClients) {
      _pageController.jumpToPage(clamped - 1);
    }
    widget.feature.setInteractiveMushaf(isOpen: true, page: clamped);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final isHost = widget.feature.isHost;
    final currentPage = widget.feature.mushafPage;

    final pageBg = isDark ? const Color(0xFF0E1116) : const Color(0xFFFAF6EE);

    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: ColoredBox(
        color: pageBg,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final boardW = constraints.maxWidth;
            final boardH = constraints.maxHeight;
            final isTwoPageSpread = boardW >= 750;
            final prevTargetPage = isTwoPageSpread
                ? (((currentPage - 1) ~/ 2) - 1) * 2 + 1
                : currentPage - 1;
            final nextTargetPage = isTwoPageSpread
                ? (((currentPage - 1) ~/ 2) + 1) * 2 + 1
                : currentPage + 1;
            final canGoPrev = prevTargetPage >= 1;
            final canGoNext = nextTargetPage <= totalPagesCount;
            const bubbleSize = 54.0;
            final bubbleLeft =
                (_bubbleNorm.dx * (boardW - bubbleSize)).clamp(8.0, (boardW - bubbleSize - 8.0).clamp(8.0, double.infinity));
            final bubbleTop =
                (_bubbleNorm.dy * (boardH - bubbleSize)).clamp(8.0, (boardH - bubbleSize - 8.0).clamp(8.0, double.infinity));

            return Stack(
              children: [
        IgnorePointer(
          ignoring: !isHost,
          child: QuranPageView(
            pageController: _pageController,
            isDarkMode: isDark,
            isTajweed: _isTajweed,
            highlights: const [],
            onPageChanged: (page) {
              _shownPage = page;
              if (isHost) {
                widget.feature.setInteractiveMushaf(isOpen: true, page: page);
              }
            },
          ),
        ),
        Positioned.fill(
          child: MushafDrawingCanvas(
            page: currentPage,
            strokes: widget.feature.mushafStrokes,
            isInteractive: isHost && !_isPanMode,
            activeTool: _tool,
            activeColor: _color,
            onStrokeCompleted: widget.feature.addStroke,
            onStrokeErased: widget.feature.eraseStroke,
          ),
        ),

        // Top Frosted-Glass Bar (Page Info + Fullscreen + Minimize + Close)
        if (!_isMinimized)
          Positioned(
            top: 10,
            left: 12,
            right: 12,
            child: Center(
              child: GlassSurface(
                radius: 24,
                blurSigma: 8,
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: Wrap(
                  spacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (isHost)
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        onPressed:
                            canGoPrev ? () => _goToPage(prevTargetPage) : null,
                        icon: const Icon(Icons.chevron_left_rounded, size: 22),
                      ),
                    InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: isHost
                          ? () async {
                              final picked = await showGoToPageDialog(
                                context,
                                currentPage: currentPage,
                                maxPage: totalPagesCount,
                              );
                              if (picked != null) _goToPage(picked);
                            }
                          : null,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: AppGlassStyle.pillDecoration(
                          context,
                          active: true,
                          radius: 14,
                        ),
                        child: Text(
                          l10n.quranPageLabel(currentPage),
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: scheme.primary,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                    if (isHost)
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        onPressed:
                            canGoNext ? () => _goToPage(nextTargetPage) : null,
                        icon: const Icon(Icons.chevron_right_rounded, size: 22),
                      ),
                    if (isHost)
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        tooltip: l10n.quranKareemTitle,
                        onPressed: () async {
                          final picked =
                              await showMeetingSurahIndexSheet(context);
                          if (picked != null) _goToPage(picked);
                        },
                        icon: const Icon(Icons.menu_book_rounded, size: 19),
                      ),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      tooltip: l10n.tajweedCheckEnabled,
                      onPressed: () => setState(() => _isTajweed = !_isTajweed),
                      icon: Icon(
                        Icons.palette_outlined,
                        size: 19,
                        color:
                            _isTajweed ? scheme.primary : scheme.onSurfaceVariant,
                      ),
                    ),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      tooltip: l10n.fullscreenAction,
                      onPressed: widget.feature.toggleMushafFullScreen,
                      icon: Icon(
                        widget.feature.isMushafFullScreen
                            ? Icons.fullscreen_exit_rounded
                            : Icons.fullscreen_rounded,
                        size: 20,
                      ),
                    ),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      onPressed: () => setState(() => _isMinimized = true),
                      icon: const Icon(Icons.compress_rounded, size: 19),
                    ),
                    if (isHost)
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        tooltip: l10n.closeMushafAction,
                        onPressed: () =>
                            widget.feature.setInteractiveMushaf(isOpen: false),
                        icon: const Icon(Icons.close_rounded, size: 20),
                      ),
                  ],
                ),
              ),
            ),
          ),

        // Bottom Drawing Toolbar (Host only)
        if (isHost && !_isMinimized)
          Positioned(
            bottom: 12,
            left: 12,
            right: 12,
            child: Center(
              child: GlassSurface(
                radius: 26,
                blurSigma: 8,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      InkWell(
                        onTap: () => setState(() => _isPanMode = true),
                        borderRadius: BorderRadius.circular(999),
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: _isPanMode
                                ? scheme.primary.withValues(alpha: 0.18)
                                : Colors.transparent,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: _isPanMode
                                  ? scheme.primary.withValues(alpha: 0.6)
                                  : Colors.transparent,
                            ),
                          ),
                          child: Icon(
                            Icons.pan_tool_rounded,
                            size: 16,
                            color: _isPanMode
                                ? scheme.primary
                                : scheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      _ToolIconChip(
                        icon: Icons.edit_rounded,
                        label: l10n.penToolLabel,
                        selected: !_isPanMode && _tool == MushafDrawTool.pen,
                        onTap: () => setState(() {
                          _isPanMode = false;
                          _tool = MushafDrawTool.pen;
                        }),
                      ),
                      const SizedBox(width: 6),
                      _ToolIconChip(
                        icon: Icons.highlight_rounded,
                        label: l10n.highlighterToolLabel,
                        selected:
                            !_isPanMode && _tool == MushafDrawTool.highlighter,
                        onTap: () => setState(() {
                          _isPanMode = false;
                          _tool = MushafDrawTool.highlighter;
                        }),
                      ),
                      const SizedBox(width: 6),
                      _ToolIconChip(
                        icon: Icons.auto_fix_normal_rounded,
                        label: l10n.eraserToolLabel,
                        selected: !_isPanMode && _tool == MushafDrawTool.eraser,
                        onTap: () => setState(() {
                          _isPanMode = false;
                          _tool = MushafDrawTool.eraser;
                        }),
                      ),
                      const SizedBox(width: 10),
                      for (final c in _palette)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 3),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(14),
                            onTap: () => setState(() {
                              _color = c;
                              _isPanMode = false;
                              if (_tool == MushafDrawTool.eraser) {
                                _tool = MushafDrawTool.pen;
                              }
                            }),
                            child: Container(
                              width: 24,
                              height: 24,
                              decoration: BoxDecoration(
                                color: c,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: _color == c
                                      ? Colors.white
                                      : Colors.transparent,
                                  width: 2.2,
                                ),
                              ),
                            ),
                          ),
                        ),
                      const SizedBox(width: 8),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        tooltip: l10n.undoAction,
                        onPressed: () =>
                            widget.feature.undoLastStroke(currentPage),
                        icon: const Icon(Icons.undo_rounded, size: 19),
                      ),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        onPressed: widget.feature.canRedoOnPage(currentPage)
                            ? () => widget.feature.redoLastStroke(currentPage)
                            : null,
                        icon: const Icon(Icons.redo_rounded, size: 19),
                      ),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        tooltip: l10n.clearPageAction,
                        onPressed: () =>
                            widget.feature.clearMushafPage(currentPage),
                        icon: Icon(
                          Icons.delete_sweep_rounded,
                          size: 19,
                          color: scheme.error,
                        ),
                      ),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        onPressed: () => setState(() => _isMinimized = true),
                        icon: const Icon(Icons.compress_rounded, size: 19),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

        // Draggable Floating Bubble when minimized
        if (_isMinimized)
          Positioned(
            left: bubbleLeft,
            top: bubbleTop,
            child: GestureDetector(
              onPanUpdate: (details) {
                final availW = (boardW - bubbleSize).clamp(1.0, double.infinity);
                final availH = (boardH - bubbleSize).clamp(1.0, double.infinity);
                setState(() {
                  _bubbleNorm = Offset(
                    ((_bubbleNorm.dx * availW + details.delta.dx) / availW)
                        .clamp(0.0, 1.0),
                    ((_bubbleNorm.dy * availH + details.delta.dy) / availH)
                        .clamp(0.0, 1.0),
                  );
                });
              },
              onTap: () => setState(() => _isMinimized = false),
              child: GlassSurface(
                radius: bubbleSize / 2,
                blurSigma: 10,
                accentColor: isHost ? _color : scheme.primary,
                child: SizedBox(
                  width: bubbleSize,
                  height: bubbleSize,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Icon(
                        isHost
                            ? switch (_tool) {
                                MushafDrawTool.pen => Icons.edit_rounded,
                                MushafDrawTool.highlighter =>
                                  Icons.highlight_rounded,
                                MushafDrawTool.eraser =>
                                  Icons.auto_fix_normal_rounded,
                              }
                            : Icons.tune_rounded,
                        color: isHost && _tool != MushafDrawTool.eraser
                            ? _color
                            : scheme.primary,
                        size: 22,
                      ),
                      Positioned(
                        bottom: 5,
                        child: Text(
                          '$currentPage',
                          style: TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w800,
                            color: scheme.onSurface.withValues(alpha: 0.75),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _ToolIconChip extends StatelessWidget {
  const _ToolIconChip({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: AppGlassStyle.pillDecoration(
          context,
          active: selected,
          radius: 16,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 16,
              color: selected ? scheme.primary : scheme.onSurfaceVariant,
            ),
            const SizedBox(width: 5),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: selected ? scheme.primary : scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

