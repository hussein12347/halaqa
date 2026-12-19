import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:halaqa/core/theme/theme.dart';
import 'package:halaqa/features/meeting/data/models/saved_html_model.dart';
import 'package:halaqa/features/meeting/presentation/manger/quran_meeting_feature.dart';
import 'package:halaqa/generated/l10n.dart';

/// Synchronized Interactive HTML Board for live co-browsing in a meeting and
/// offline viewing anytime from the saved library.
/// Both teacher and student can scroll, click, and interact with form controls;
/// every action syncs bidirectionally in real time.
class InteractiveHtmlBoard extends StatefulWidget {
  const InteractiveHtmlBoard({
    super.key,
    this.feature,
    this.savedHtml,
  }) : assert(feature != null || savedHtml != null);

  final QuranMeetingFeature? feature;
  final SavedHtmlModel? savedHtml;

  @override
  State<InteractiveHtmlBoard> createState() => _InteractiveHtmlBoardState();
}

class _InteractiveHtmlBoardState extends State<InteractiveHtmlBoard> {
  InAppWebViewController? _webController;
  StreamSubscription<Map<String, dynamic>>? _domEventsSub;
  String? _loadedPath;
  bool _isMinimized = false;
  Offset _bubbleNorm = const Offset(0.88, 0.84);

  bool get _isMeetingMode => widget.feature != null;

  @override
  void initState() {
    super.initState();
    widget.feature?.addListener(_onFeatureChanged);
    _domEventsSub = widget.feature?.htmlDomEvents.listen(_applyRemoteDomEvent);
  }

  @override
  void didUpdateWidget(covariant InteractiveHtmlBoard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.feature != widget.feature) {
      oldWidget.feature?.removeListener(_onFeatureChanged);
      unawaited(_domEventsSub?.cancel());
      widget.feature?.addListener(_onFeatureChanged);
      _domEventsSub =
          widget.feature?.htmlDomEvents.listen(_applyRemoteDomEvent);
    }
    unawaited(_loadCurrentHtmlIfChanged());
  }

  void _onFeatureChanged() {
    if (!mounted) return;
    unawaited(_loadCurrentHtmlIfChanged());
    setState(() {});
  }

  Future<void> _loadCurrentHtmlIfChanged() async {
    final controller = _webController;
    final path = widget.feature?.activeHtmlPath ?? widget.savedHtml?.filePath;
    if (controller == null || path == null || path.isEmpty) return;
    if (path == _loadedPath) return;
    _loadedPath = path;
    try {
      final htmlContent = await File(path).readAsString();
      await controller.loadData(
        data: htmlContent,
        mimeType: 'text/html',
        encoding: 'utf-8',
      );
    } catch (_) {}
  }

  Future<void> _injectCoBrowsingBridge(InAppWebViewController controller) async {
    if (!_isMeetingMode) return;
    const js = r'''
(function() {
  if (window.__halaqaBridgeInstalled) return;
  window.__halaqaBridgeInstalled = true;
  window.__halaqaSyncing = false;

  function emit(payload) {
    if (window.__halaqaSyncing) return;
    if (window.flutter_inappwebview && window.flutter_inappwebview.callHandler) {
      window.flutter_inappwebview.callHandler('halaqaDomEvent', payload);
    }
  }

  function cssPath(el) {
    if (!el || el.nodeType !== 1) return '';
    if (el.id) {
      try {
        if (document.querySelectorAll('#' + CSS.escape(el.id)).length === 1) {
          return '#' + CSS.escape(el.id);
        }
      } catch (e) {}
    }
    var parts = [];
    while (el && el.nodeType === 1 && el !== document.body && el !== document.documentElement) {
      var tag = el.tagName.toLowerCase();
      var sib = el;
      var idx = 1;
      while ((sib = sib.previousElementSibling) != null) {
        if (sib.tagName.toLowerCase() === tag) idx++;
      }
      parts.unshift(tag + ':nth-of-type(' + idx + ')');
      el = el.parentElement;
    }
    return parts.join(' > ');
  }

  var scrollTimer = null;
  window.addEventListener('scroll', function() {
    if (window.__halaqaSyncing) return;
    if (scrollTimer) clearTimeout(scrollTimer);
    scrollTimer = setTimeout(function() {
      var maxX = Math.max(1, document.documentElement.scrollWidth - window.innerWidth);
      var maxY = Math.max(1, document.documentElement.scrollHeight - window.innerHeight);
      emit({
        type: 'scroll',
        rx: window.scrollX / maxX,
        ry: window.scrollY / maxY
      });
    }, 45);
  }, { passive: true });

  document.addEventListener('click', function(e) {
    if (window.__halaqaSyncing || e.isTrusted === false) return;
    var el = e.target;
    emit({
      type: 'click',
      selector: cssPath(el),
      rx: e.clientX / Math.max(1, window.innerWidth),
      ry: e.clientY / Math.max(1, window.innerHeight)
    });
  }, true);

  function handleField(e) {
    if (window.__halaqaSyncing || e.isTrusted === false) return;
    var el = e.target;
    if (!el) return;
    emit({
      type: 'input',
      selector: cssPath(el),
      value: el.value !== undefined ? String(el.value) : '',
      checked: !!el.checked,
      isCheck: el.type === 'checkbox' || el.type === 'radio'
    });
  }
  document.addEventListener('input', handleField, true);
  document.addEventListener('change', handleField, true);

  window.__halaqaApplyEvent = function(ev) {
    if (!ev || !ev.type) return;
    window.__halaqaSyncing = true;
    try {
      if (ev.type === 'scroll') {
        var maxX = Math.max(1, document.documentElement.scrollWidth - window.innerWidth);
        var maxY = Math.max(1, document.documentElement.scrollHeight - window.innerHeight);
        window.scrollTo({
          left: (ev.rx || 0) * maxX,
          top: (ev.ry || 0) * maxY,
          behavior: 'auto'
        });
      } else if (ev.type === 'click') {
        var target = null;
        if (ev.selector) {
          try { target = document.querySelector(ev.selector); } catch (e) {}
        }
        if (!target && ev.rx !== undefined && ev.ry !== undefined) {
          target = document.elementFromPoint(
            ev.rx * window.innerWidth,
            ev.ry * window.innerHeight
          );
        }
        if (target && typeof target.click === 'function') {
          target.click();
        }
      } else if (ev.type === 'input') {
        var field = null;
        if (ev.selector) {
          try { field = document.querySelector(ev.selector); } catch (e) {}
        }
        if (field) {
          if (ev.isCheck) {
            field.checked = !!ev.checked;
          } else if (ev.value !== undefined) {
            field.value = ev.value;
          }
          field.dispatchEvent(new Event('input', { bubbles: true }));
          field.dispatchEvent(new Event('change', { bubbles: true }));
        }
      }
    } finally {
      setTimeout(function() { window.__halaqaSyncing = false; }, 90);
    }
  };
})();
''';
    await controller.evaluateJavascript(source: js);
  }

  Future<void> _applyRemoteDomEvent(Map<String, dynamic> event) async {
    final controller = _webController;
    if (controller == null) return;
    final encoded = jsonEncode(event);
    try {
      await controller.evaluateJavascript(
        source: 'if (window.__halaqaApplyEvent) window.__halaqaApplyEvent($encoded);',
      );
    } catch (_) {}
  }

  @override
  void dispose() {
    widget.feature?.removeListener(_onFeatureChanged);
    unawaited(_domEventsSub?.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final feature = widget.feature;
    final primary = Theme.of(context).colorScheme.primary;
    final isFullScreen = feature?.isMushafFullScreen ?? false;
    final isReceiving = feature?.isReceivingHtml ?? false;
    final progress = feature?.htmlReceiveProgress ?? 0;
    final htmlName =
        feature?.activeHtmlName ?? widget.savedHtml?.fileName ?? 'HTML';
    final htmlPath = feature?.activeHtmlPath ?? widget.savedHtml?.filePath;

    if (_isMeetingMode && _isMinimized) {
      return LayoutBuilder(
        builder: (context, constraints) {
          const bubbleSize = 62.0;
          final maxX = (constraints.maxWidth - bubbleSize).clamp(0.0, 9999.0);
          final maxY = (constraints.maxHeight - bubbleSize).clamp(0.0, 9999.0);
          final left = (_bubbleNorm.dx * maxX).clamp(8.0, maxX);
          final top = (_bubbleNorm.dy * maxY).clamp(8.0, maxY);
          return Stack(
            children: [
              Positioned(
                left: left,
                top: top,
                child: GestureDetector(
                  onPanUpdate: (d) {
                    setState(() {
                      final nextX =
                          ((left + d.delta.dx) / (maxX == 0 ? 1 : maxX))
                              .clamp(0.0, 1.0);
                      final nextY =
                          ((top + d.delta.dy) / (maxY == 0 ? 1 : maxY))
                              .clamp(0.0, 1.0);
                      _bubbleNorm = Offset(nextX, nextY);
                    });
                  },
                  onTap: () => setState(() => _isMinimized = false),
                  child: GlassSurface(
                    radius: 999,
                    blurSigma: 14,
                    tintOpacity: 0.78,
                    useGradient: false,
                    child: const SizedBox(
                      width: bubbleSize,
                      height: bubbleSize,
                      child: Icon(
                        Icons.html_rounded,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      );
    }

    final board = Stack(
      children: [
        Positioned.fill(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              10,
              isFullScreen ? 64 : 60,
              10,
              12,
            ),
            child: isReceiving
                ? Center(
                    child: GlassSurface(
                      radius: 22,
                      blurSigma: 14,
                      tintOpacity: 0.78,
                      useGradient: false,
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.html_rounded, size: 40, color: primary),
                          const SizedBox(height: 12),
                          Text(
                            s.receivingHtmlLabel,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF0F172A),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            htmlName,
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
                        ],
                      ),
                    ),
                  )
                : ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: htmlPath == null
                        ? const Center(child: CircularProgressIndicator())
                        : InAppWebView(
                            initialSettings: InAppWebViewSettings(
                              javaScriptEnabled: true,
                              transparentBackground: false,
                              supportZoom: true,
                            ),
                            onWebViewCreated: (controller) {
                              _webController = controller;
                              if (_isMeetingMode) {
                                controller.addJavaScriptHandler(
                                  handlerName: 'halaqaDomEvent',
                                  callback: (args) {
                                    if (args.isNotEmpty && args.first is Map) {
                                      unawaited(
                                        feature?.sendHtmlDomEvent(
                                          Map<String, dynamic>.from(
                                            args.first as Map,
                                          ),
                                        ),
                                      );
                                    }
                                    return null;
                                  },
                                );
                              }
                              unawaited(_loadCurrentHtmlIfChanged());
                            },
                            onLoadStop: (controller, url) async {
                              await _injectCoBrowsingBridge(controller);
                            },
                          ),
                  ),
          ),
        ),
        Positioned(
          top: 10,
          left: 10,
          right: 10,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final compact = constraints.maxWidth < 520;
              return Center(
                child: GlassSurface(
                  radius: 999,
                  blurSigma: 12,
                  tintOpacity: 0.8,
                  useGradient: false,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  child: Row(
                    mainAxisSize: compact ? MainAxisSize.max : MainAxisSize.min,
                    children: [
                      Icon(Icons.language_rounded, size: 16, color: primary),
                      const SizedBox(width: 6),
                      if (compact)
                        Expanded(
                          child: Text(
                            htmlName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF0F172A),
                            ),
                          ),
                        )
                      else
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 180),
                          child: Text(
                            htmlName,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF0F172A),
                            ),
                          ),
                        ),
                      if (_isMeetingMode) ...[
                        const SizedBox(width: 6),
                        if (compact)
                          Tooltip(
                            message: s.coBrowsingActiveBadge,
                            child: Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                color: Color(0xFF10B981),
                                shape: BoxShape.circle,
                              ),
                            ),
                          )
                        else
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: primary.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              s.coBrowsingActiveBadge,
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                color: primary,
                              ),
                            ),
                          ),
                        const SizedBox(width: 4),
                        InkWell(
                          onTap: feature?.toggleMushafFullScreen,
                          borderRadius: BorderRadius.circular(999),
                          child: Padding(
                            padding: const EdgeInsets.all(5),
                            child: Icon(
                              isFullScreen
                                  ? Icons.fullscreen_exit_rounded
                                  : Icons.fullscreen_rounded,
                              size: 18,
                              color: const Color(0xFF0F172A),
                            ),
                          ),
                        ),
                        InkWell(
                          onTap: () => setState(() => _isMinimized = true),
                          borderRadius: BorderRadius.circular(999),
                          child: const Padding(
                            padding: EdgeInsets.all(5),
                            child: Icon(
                              Icons.minimize_rounded,
                              size: 18,
                              color: Color(0xFF0F172A),
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(width: 2),
                      InkWell(
                        onTap: () {
                          if (feature != null) {
                            unawaited(feature.closeHtmlBoard());
                          } else {
                            Navigator.of(context).pop();
                          }
                        },
                        borderRadius: BorderRadius.circular(999),
                        child: const Padding(
                          padding: EdgeInsets.all(5),
                          child: Icon(
                            Icons.close_rounded,
                            size: 18,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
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

