import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:halaqa/core/helpers/hive_helper.dart';
import 'package:halaqa/core/theme/theme.dart';
import 'package:halaqa/features/meeting/data/models/mushaf_stroke.dart';
import 'package:halaqa/features/meeting/data/models/saved_pdf_model.dart';
import 'package:halaqa/features/meeting/presentation/manger/quran_meeting_feature.dart';
import 'package:halaqa/features/meeting/presentation/widgets/meeting_board_navigation_dialogs.dart';
import 'package:halaqa/features/meeting/presentation/widgets/mushaf_drawing_canvas.dart';
import 'package:halaqa/generated/l10n.dart';
import 'package:pdfrx/pdfrx.dart';

/// Synchronized Interactive PDF Board for live meetings and offline viewing.
/// - In live meeting mode (`feature != null`):
///   - Teacher can draw (pen, highlighter, colors, eraser, undo, redo, clear),
///     navigate pages, toggle fullscreen, or minimize to a draggable bubble.
///   - Students view the PDF from local cache (or download once via P2P) and
///     can choose whether to save the teacher's annotations (`saveAnnotations`).
/// - In offline standalone mode (`savedPdf != null`):
///   - Anyone can reopen saved PDFs from the app anytime, with or without saved
///     teacher annotations.
class InteractivePdfBoard extends StatefulWidget {
  const InteractivePdfBoard({
    super.key,
    this.feature,
    this.savedPdf,
  }) : assert(feature != null || savedPdf != null);

  final QuranMeetingFeature? feature;
  final SavedPdfModel? savedPdf;

  @override
  State<InteractivePdfBoard> createState() => _InteractivePdfBoardState();
}

class _InteractivePdfBoardState extends State<InteractivePdfBoard> {
  PdfDocument? _document;
  String? _loadedPath;
  bool _loadingDoc = false;
  int _localPage = 1;
  bool _localShowAnnotations = true;
  SavedPdfModel? _localSavedPdf;
  List<MushafStroke> _localStrokes = const [];

  MushafDrawTool _tool = MushafDrawTool.pen;
  Color _color = const Color(0xFFEF4444);
  bool _barsMinimized = false;
  bool _isPanMode = true;
  final TransformationController _zoomController = TransformationController();
  double _zoom = 1.0;
  Offset? _dragStart;
  int _activePointers = 0;
  Size _viewportSize = Size.zero;

  void _setZoom(double next) {
    final clamped = next.clamp(1.0, 4.0);
    setState(() {
      _zoom = clamped;
      if (clamped <= 1.0 || _viewportSize == Size.zero) {
        _zoomController.value = Matrix4.identity();
      } else {
        final cx = _viewportSize.width / 2;
        final cy = _viewportSize.height / 2;
        final tx = cx * (1.0 - clamped);
        final ty = cy * (1.0 - clamped);
        _zoomController.value = Matrix4.diagonal3Values(clamped, clamped, 1.0)
          ..setTranslationRaw(tx, ty, 0.0);
      }
    });
  }

  void _zoomIn() => _setZoom(_zoom + 0.25);
  void _zoomOut() => _setZoom(_zoom - 0.25);
  void _resetZoom() => _setZoom(1.0);

  static const _palette = [
    Color(0xFFEF4444),
    Color(0xFFF59E0B),
    Color(0xFF3B82F6),
    Color(0xFF10B981),
    Color(0xFF111827),
  ];

  bool get _isMeetingMode => widget.feature != null;
  bool get _isHost => widget.feature?.isHost ?? false;

  @override
  void initState() {
    super.initState();
    _localSavedPdf = widget.savedPdf;
    if (_localSavedPdf != null) {
      _localStrokes = _localSavedPdf!.decodeStrokes();
      _localShowAnnotations = _localSavedPdf!.saveAnnotations;
    }
    widget.feature?.addListener(_onFeatureChanged);
    unawaited(_syncDocument());
  }

  @override
  void didUpdateWidget(covariant InteractivePdfBoard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.feature != widget.feature) {
      oldWidget.feature?.removeListener(_onFeatureChanged);
      widget.feature?.addListener(_onFeatureChanged);
    }
    unawaited(_syncDocument());
  }

  void _onFeatureChanged() {
    if (!mounted) return;
    unawaited(_syncDocument());
    setState(() {});
  }

  Future<void> _syncDocument() async {
    final path = widget.feature?.activePdfPath ?? _localSavedPdf?.filePath;
    if (path == null || path.isEmpty) {
      if (_loadedPath != null) {
        final old = _document;
        _document = null;
        _loadedPath = null;
        await old?.dispose();
        if (mounted) setState(() {});
      }
      return;
    }
    if (path == _loadedPath || _loadingDoc) return;
    _loadingDoc = true;
    try {
      final doc = await PdfDocument.openFile(path);
      final old = _document;
      if (!mounted) {
        await doc.dispose();
        return;
      }
      _document = doc;
      _loadedPath = path;
      await old?.dispose();
    } catch (_) {
      // Keep UI responsive if file fails to open.
    } finally {
      _loadingDoc = false;
      if (mounted) setState(() {});
    }
  }

  @override
  void dispose() {
    widget.feature?.removeListener(_onFeatureChanged);
    _zoomController.dispose();
    unawaited(_document?.dispose());
    super.dispose();
  }

  int get _currentPage {
    final raw = widget.feature?.pdfPage ?? _localPage;
    final maxPage = _document?.pages.length ?? 1;
    return raw.clamp(1, maxPage < 1 ? 1 : maxPage);
  }

  void _goToPage(int page) {
    final maxPage = _document?.pages.length ?? 1;
    final clamped = page.clamp(1, maxPage < 1 ? 1 : maxPage);
    if (widget.feature != null) {
      unawaited(widget.feature!.setPdfPage(clamped));
    } else {
      setState(() => _localPage = clamped);
    }
  }

  Future<void> _toggleSaveAnnotations() async {
    final s = S.of(context);
    if (widget.feature != null) {
      await widget.feature!.toggleSavePdfAnnotations();
      if (!mounted) return;
      final saved = widget.feature!.savePdfAnnotations;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            saved ? s.annotationsSavedMessage : s.annotationsRemovedMessage,
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final model = _localSavedPdf;
    if (model == null) return;
    if (model.saveAnnotations) {
      setState(() => _localShowAnnotations = !_localShowAnnotations);
    } else {
      final updated = model.copyWith(saveAnnotations: false);
      await HiveHelper.savePdf(updated);
      setState(() => _localShowAnnotations = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final feature = widget.feature;
    final pageCount = _document?.pages.length ?? 1;
    final currentPage = _currentPage;
    final isFullScreen = feature?.isMushafFullScreen ?? false;
    final isReceiving = feature?.isReceivingPdf ?? false;
    final progress = feature?.pdfReceiveProgress ?? 0;
    final pdfName =
        feature?.activePdfName ?? _localSavedPdf?.fileName ?? 'PDF';

    final strokes = feature != null
        ? feature.pdfStrokes
        : (_localShowAnnotations ? _localStrokes : const <MushafStroke>[]);

    final pageObj = (_document != null &&
            currentPage >= 1 &&
            currentPage <= _document!.pages.length)
        ? _document!.pages[currentPage - 1]
        : null;
    final aspect = (pageObj != null && pageObj.height > 0)
        ? (pageObj.width / pageObj.height)
        : 0.707;

    final board = Stack(
      children: [
        Positioned.fill(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(6),
              child: isReceiving
                  ? _ReceivingPdfCard(
                      fileName: pdfName,
                      progress: progress,
                      label: s.receivingPdfLabel,
                    )
                  : _document == null
                      ? const Center(child: CircularProgressIndicator())
                      : LayoutBuilder(
                          builder: (context, constraints) {
                            _viewportSize = constraints.biggest;
                            return Listener(
                          onPointerDown: (event) {
                            setState(() => _activePointers++);
                            if (_isPanMode &&
                                _zoom <= 1.01 &&
                                (_isHost || !_isMeetingMode)) {
                              _dragStart = event.position;
                            } else {
                              _dragStart = null;
                            }
                          },
                          onPointerUp: (event) {
                            setState(() {
                              _activePointers =
                                  (_activePointers - 1).clamp(0, 10);
                            });
                            final start = _dragStart;
                            _dragStart = null;
                            if (start == null ||
                                !_isPanMode ||
                                _zoom > 1.01 ||
                                !(_isHost || !_isMeetingMode)) {
                              return;
                            }
                            final dx = event.position.dx - start.dx;
                            final dy = event.position.dy - start.dy;
                            if (dx.abs() > 45 && dx.abs() > dy.abs() * 1.1) {
                              if (dx < 0 && currentPage < pageCount) {
                                _goToPage(currentPage + 1);
                              } else if (dx > 0 && currentPage > 1) {
                                _goToPage(currentPage - 1);
                              }
                            }
                          },
                          onPointerCancel: (_) {
                            setState(() {
                              _activePointers =
                                  (_activePointers - 1).clamp(0, 10);
                            });
                            _dragStart = null;
                          },
                          onPointerSignal: (event) {
                            if (event is PointerScrollEvent) {
                              final isCtrl =
                                  HardwareKeyboard.instance.isControlPressed;
                              if (isCtrl) {
                                if (event.scrollDelta.dy < 0) {
                                  _zoomIn();
                                } else if (event.scrollDelta.dy > 0) {
                                  _zoomOut();
                                }
                              } else if (_isPanMode &&
                                  _zoom <= 1.01 &&
                                  (_isHost || !_isMeetingMode)) {
                                if (event.scrollDelta.dy > 0 &&
                                    currentPage < pageCount) {
                                  _goToPage(currentPage + 1);
                                } else if (event.scrollDelta.dy < 0 &&
                                    currentPage > 1) {
                                  _goToPage(currentPage - 1);
                                }
                              }
                            }
                          },
                          child: InteractiveViewer(
                              transformationController: _zoomController,
                              minScale: 1.0,
                              maxScale: 4.0,
                              scaleEnabled: _activePointers >= 2,
                              panEnabled:
                                  (!_isHost || _isPanMode) && _zoom > 1.01,
                              onInteractionEnd: (_) {
                                final scale =
                                    _zoomController.value.getMaxScaleOnAxis();
                                if ((scale - _zoom).abs() > 0.01) {
                                  setState(() {
                                    _zoom = scale.clamp(1.0, 4.0);
                                  });
                                }
                              },
                              child: Center(
                                child: AspectRatio(
                                  aspectRatio: aspect,
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(14),
                                    child: Container(
                                      color: Colors.white,
                                      child: Stack(
                                        fit: StackFit.expand,
                                        children: [
                                          PdfPageView(
                                            document: _document,
                                            pageNumber: currentPage,
                                            decoration: const BoxDecoration(
                                              color: Colors.white,
                                            ),
                                          ),
                                          MushafDrawingCanvas(
                                            page: currentPage,
                                            strokes: strokes,
                                            isInteractive:
                                                _isHost && !_isPanMode,
                                            activeTool: _tool,
                                            activeColor: _color,
                                            onStrokeCompleted: (stroke) {
                                              if (feature != null) {
                                                unawaited(
                                                  feature.addPdfStroke(stroke),
                                                );
                                              }
                                            },
                                            onStrokeErased: (strokeId) {
                                              if (feature != null) {
                                                unawaited(
                                                  feature
                                                      .erasePdfStroke(strokeId),
                                                );
                                              }
                                            },
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          );
                          },
                        ),
            ),
          ),
        ),
        if (_barsMinimized)
          _DraggableGlassBubble(
            onTap: () => setState(() => _barsMinimized = false),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.tune_rounded,
                  size: 18,
                  color: Theme.of(context).colorScheme.primary,
                ),
                Text(
                  '$currentPage/$pageCount',
                  style: const TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF0F172A),
                  ),
                ),
              ],
            ),
          )
        else
          Positioned(
            top: 10,
            left: 10,
            right: 10,
            child: LayoutBuilder(
            builder: (context, constraints) {
              final isCompactBar = constraints.maxWidth < 600;
              final pageNavControls = Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _SmallGlassIconBtn(
                    icon: Icons.chevron_left_rounded,
                    onTap: (_isHost || !_isMeetingMode) && currentPage > 1
                        ? () => _goToPage(currentPage - 1)
                        : null,
                  ),
                  InkWell(
                    borderRadius: BorderRadius.circular(999),
                    onTap: (_isHost || !_isMeetingMode)
                        ? () async {
                            final picked = await showGoToPageDialog(
                              context,
                              currentPage: currentPage,
                              maxPage: pageCount,
                            );
                            if (picked != null) _goToPage(picked);
                          }
                        : null,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 4,
                      ),
                      child: Text(
                        '$currentPage / $pageCount',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                    ),
                  ),
                  _SmallGlassIconBtn(
                    icon: Icons.chevron_right_rounded,
                    onTap: (_isHost || !_isMeetingMode) &&
                            currentPage < pageCount
                        ? () => _goToPage(currentPage + 1)
                        : null,
                  ),
                  const SizedBox(width: 4),
                  _SmallGlassIconBtn(
                    icon: Icons.zoom_out_rounded,
                    onTap: _zoom > 1.0 ? _zoomOut : null,
                  ),
                  InkWell(
                    onTap: _zoom > 1.0 ? _resetZoom : null,
                    borderRadius: BorderRadius.circular(999),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Text(
                        '${(_zoom * 100).round()}%',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                    ),
                  ),
                  _SmallGlassIconBtn(
                    icon: Icons.zoom_in_rounded,
                    onTap: _zoom < 4.0 ? _zoomIn : null,
                  ),
                ],
              );

              final actionControls = <Widget>[
                if (!_isHost &&
                    (_isMeetingMode ||
                        (_localSavedPdf?.saveAnnotations ?? false))) ...[
                  const SizedBox(width: 4),
                  _SaveAnnotationsPill(
                    isSaved: _isMeetingMode
                        ? (feature?.savePdfAnnotations ?? false)
                        : _localShowAnnotations,
                    label: _isMeetingMode
                        ? ((feature?.savePdfAnnotations ?? false)
                            ? s.annotationsSavedBadge
                            : s.saveAnnotationsAction)
                        : s.annotationsSavedBadge,
                    compact: isCompactBar,
                    onTap: _toggleSaveAnnotations,
                  ),
                ],
                if (_isMeetingMode) ...[
                  const SizedBox(width: 2),
                  _SmallGlassIconBtn(
                    icon: isFullScreen
                        ? Icons.fullscreen_exit_rounded
                        : Icons.fullscreen_rounded,
                    onTap: feature?.toggleMushafFullScreen,
                  ),
                ],
                _SmallGlassIconBtn(
                  icon: Icons.unfold_less_rounded,
                  onTap: () => setState(() => _barsMinimized = true),
                ),
                _SmallGlassIconBtn(
                  icon: Icons.close_rounded,
                  onTap: () {
                    if (feature != null) {
                      unawaited(feature.closePdfBoard());
                    } else {
                      Navigator.of(context).pop();
                    }
                  },
                ),
              ];

              if (isCompactBar) {
                return GlassSurface(
                  radius: 20,
                  blurSigma: 5,
                  tintOpacity: 0.68,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.picture_as_pdf_rounded,
                            size: 16,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              pdfName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF0F172A),
                              ),
                            ),
                          ),
                          ...actionControls,
                        ],
                      ),
                      const SizedBox(height: 2),
                      Center(child: pageNavControls),
                    ],
                  ),
                );
              }

              return Center(
                child: GlassSurface(
                  radius: 999,
                  blurSigma: 5,
                  tintOpacity: 0.68,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.picture_as_pdf_rounded,
                        size: 16,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      const SizedBox(width: 6),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 140),
                        child: Text(
                          pdfName,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      pageNavControls,
                      ...actionControls,
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        if (_isHost && feature != null && !_barsMinimized)
          Positioned(
            bottom: 10,
            left: 10,
            right: 10,
            child: Center(
              child: GlassSurface(
                radius: 24,
                blurSigma: 5,
                tintOpacity: 0.72,
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                child: Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    InkWell(
                      onTap: () => setState(() => _isPanMode = true),
                      borderRadius: BorderRadius.circular(999),
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: _isPanMode
                              ? Theme.of(context)
                                  .colorScheme
                                  .primary
                                  .withValues(alpha: 0.18)
                              : Colors.transparent,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: _isPanMode
                                ? Theme.of(context)
                                    .colorScheme
                                    .primary
                                    .withValues(alpha: 0.6)
                                : Colors.transparent,
                          ),
                        ),
                        child: Icon(
                          Icons.pan_tool_rounded,
                          size: 16,
                          color: _isPanMode
                              ? Theme.of(context).colorScheme.primary
                              : const Color(0xFF334155),
                        ),
                      ),
                    ),
                    _ToolChip(
                      icon: Icons.edit_rounded,
                      label: s.penToolLabel,
                      selected: !_isPanMode && _tool == MushafDrawTool.pen,
                      onTap: () => setState(() {
                        _isPanMode = false;
                        _tool = MushafDrawTool.pen;
                      }),
                    ),
                    _ToolChip(
                      icon: Icons.highlight_rounded,
                      label: s.highlighterToolLabel,
                      selected:
                          !_isPanMode && _tool == MushafDrawTool.highlighter,
                      onTap: () => setState(() {
                        _isPanMode = false;
                        _tool = MushafDrawTool.highlighter;
                      }),
                    ),
                    _ToolChip(
                      icon: Icons.auto_fix_normal_rounded,
                      label: s.eraserToolLabel,
                      selected: !_isPanMode && _tool == MushafDrawTool.eraser,
                      onTap: () => setState(() {
                        _isPanMode = false;
                        _tool = MushafDrawTool.eraser;
                      }),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (final c in _palette)
                          GestureDetector(
                            onTap: () => setState(() => _color = c),
                            child: Container(
                              width: 22,
                              height: 22,
                              margin: const EdgeInsets.symmetric(horizontal: 2.5),
                              decoration: BoxDecoration(
                                color: c,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: _color == c
                                      ? Colors.white
                                      : Colors.transparent,
                                  width: 2.5,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _SmallGlassIconBtn(
                          icon: Icons.undo_rounded,
                          onTap: () =>
                              unawaited(feature.undoLastPdfStroke(currentPage)),
                        ),
                        _SmallGlassIconBtn(
                          icon: Icons.redo_rounded,
                          onTap: feature.canRedoPdfOnPage(currentPage)
                              ? () => unawaited(
                                    feature.redoLastPdfStroke(currentPage),
                                  )
                              : null,
                        ),
                        _SmallGlassIconBtn(
                          icon: Icons.delete_sweep_rounded,
                          color: const Color(0xFFDC2626),
                          onTap: () =>
                              unawaited(feature.clearPdfPage(currentPage)),
                        ),
                        _SmallGlassIconBtn(
                          icon: Icons.unfold_less_rounded,
                          onTap: () => setState(() => _barsMinimized = true),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );

    if (!_isMeetingMode) {
      return Scaffold(
        backgroundColor: const Color(0xFF0F172A),
        body: SafeArea(child: board),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(isFullScreen ? 0 : 18),
      ),
      child: board,
    );
  }
}

class _ReceivingPdfCard extends StatelessWidget {
  const _ReceivingPdfCard({
    required this.fileName,
    required this.progress,
    required this.label,
  });

  final String fileName;
  final double progress;
  final String label;

  @override
  Widget build(BuildContext context) {
    final pct = (progress * 100).round().clamp(0, 100);
    return GlassSurface(
      radius: 22,
      blurSigma: 14,
      tintOpacity: 0.78,
      useGradient: false,
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.picture_as_pdf_rounded,
            size: 40,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(height: 12),
          Text(
            label,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            fileName,
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF475569),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: 220,
            child: LinearProgressIndicator(
              value: progress > 0 ? progress : null,
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '$pct%',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: Color(0xFF0F172A),
            ),
          ),
        ],
      ),
    );
  }
}

class _SaveAnnotationsPill extends StatelessWidget {
  const _SaveAnnotationsPill({
    required this.isSaved,
    required this.label,
    required this.onTap,
    this.compact = false,
  });

  final bool isSaved;
  final String label;
  final VoidCallback onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return Tooltip(
      message: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 8 : 10,
            vertical: 5,
          ),
          decoration: BoxDecoration(
            color: isSaved
                ? primary.withValues(alpha: 0.16)
                : const Color(0xFF0F172A).withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: isSaved
                  ? primary.withValues(alpha: 0.55)
                  : const Color(0xFF0F172A).withValues(alpha: 0.15),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isSaved
                    ? Icons.bookmark_added_rounded
                    : Icons.bookmark_add_outlined,
                size: 15,
                color: isSaved ? primary : const Color(0xFF0F172A),
              ),
              if (!compact) ...[
                const SizedBox(width: 5),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: isSaved ? primary : const Color(0xFF0F172A),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ToolChip extends StatelessWidget {
  const _ToolChip({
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
    final primary = Theme.of(context).colorScheme.primary;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: selected
              ? primary.withValues(alpha: 0.18)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected
                ? primary.withValues(alpha: 0.6)
                : Colors.transparent,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 15,
              color: selected ? primary : const Color(0xFF334155),
            ),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: selected ? primary : const Color(0xFF334155),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DraggableGlassBubble extends StatefulWidget {
  const _DraggableGlassBubble({
    required this.onTap,
    required this.child,
  });

  final VoidCallback onTap;
  final Widget child;

  @override
  State<_DraggableGlassBubble> createState() => _DraggableGlassBubbleState();
}

class _DraggableGlassBubbleState extends State<_DraggableGlassBubble> {
  static const double _size = 52.0;
  final ValueNotifier<Offset?> _pos = ValueNotifier<Offset?>(null);
  double _dragDistance = 0;

  @override
  void dispose() {
    _pos.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final maxX = (constraints.maxWidth - _size - 8).clamp(8.0, 9999.0);
          final maxY = (constraints.maxHeight - _size - 8).clamp(8.0, 9999.0);
          final initial = Offset(maxX, maxY * 0.85);

          final bubble = GlassSurface(
            radius: 999,
            blurSigma: 6,
            tintOpacity: 0.72,
            child: SizedBox(
              width: _size,
              height: _size,
              child: Center(child: widget.child),
            ),
          );

          return ValueListenableBuilder<Offset?>(
            valueListenable: _pos,
            child: bubble,
            builder: (context, value, cachedBubble) {
              final current = value ?? initial;
              final left = current.dx.clamp(8.0, maxX);
              final top = current.dy.clamp(8.0, maxY);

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
                        final cur = _pos.value ?? Offset(left, top);
                        _pos.value = Offset(
                          (cur.dx + e.delta.dx).clamp(8.0, maxX),
                          (cur.dy + e.delta.dy).clamp(8.0, maxY),
                        );
                      },
                      onPointerUp: (_) {
                        if (_dragDistance < 6.0) {
                          widget.onTap();
                        }
                      },
                      child: cachedBubble!,
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

class _SmallGlassIconBtn extends StatelessWidget {
  const _SmallGlassIconBtn({
    required this.icon,
    required this.onTap,
    this.color,
  });

  final IconData icon;
  final VoidCallback? onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Padding(
        padding: const EdgeInsets.all(5),
        child: Icon(
          icon,
          size: 18,
          color: onTap == null
              ? const Color(0xFF94A3B8)
              : (color ?? const Color(0xFF0F172A)),
        ),
      ),
    );
  }
}

