
import 'package:flutter/material.dart';
import 'package:halaqa/generated/l10n.dart';

class HoverBackButton extends StatefulWidget {
  final Widget child;
  final VoidCallback onBack;

  const HoverBackButton({
    super.key,
    required this.child,
    required this.onBack,
  });

  @override
  State<HoverBackButton> createState() =>
      _HoverBackButtonState();
}

class _HoverBackButtonState extends State<HoverBackButton> {
  bool _isVisible = false;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Stack(
      fit: StackFit.expand,
      children: [
        widget.child,

        Positioned(
          top: MediaQuery.paddingOf(context).top,
          left: 0,
          right: 0,
          height: 80,
          child: MouseRegion(
            opaque: false,
            onEnter: (_) {
              setState(() => _isVisible = true);
            },
            onExit: (_) {
              setState(() => _isVisible = false);
            },
        child: Align(
  alignment: Alignment.topCenter,
  child: Padding(
    padding: const EdgeInsets.only(top: 12),
    child: IgnorePointer(
      ignoring: !_isVisible,
      child: AnimatedSlide(
        offset: _isVisible
            ? Offset.zero
            : const Offset(0, -0.5),
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
        child: AnimatedOpacity(
          opacity: _isVisible ? 1 : 0,
          duration: const Duration(milliseconds: 200),
          child: Material(
            color: colorScheme.surfaceContainer,
            elevation: 4,
            shape: const CircleBorder(),
            clipBehavior: Clip.antiAlias,
            child: IconButton(
              onPressed: widget.onBack,
              tooltip: S.of(context).back,
              icon: const Icon(
                Icons.close_rounded,
                size: 24,
              ),
            ),
          ),
        ),
      ),
    ),
  ),
),),
        ),
      ],
    );
  }
}
