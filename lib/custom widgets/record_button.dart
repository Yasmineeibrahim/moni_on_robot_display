import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:moni_on_robot_display/app_colors.dart';

/// Round red record button with a glow. While it is held down a red circle
/// grows out of it until it fills the whole screen (then [onCompleted] is
/// called). Releasing early shrinks the circle back into the button.
class RecordButton extends StatefulWidget {
  final VoidCallback? onCompleted;
  final double size;
  final bool enabled;
  final Duration holdDuration;

  const RecordButton({
    super.key,
    this.onCompleted,
    this.size = 120,
    this.enabled = true,
    this.holdDuration = const Duration(milliseconds: 1800),
  });

  @override
  State<RecordButton> createState() => _RecordButtonState();
}

class _RecordButtonState extends State<RecordButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  /// Scale the inner dot needs to cover the screen from the button centre.
  double _maxScale = 20;

  @override
  void initState() {
    super.initState();
    _controller =
        AnimationController(vsync: this, duration: widget.holdDuration)
          ..addStatusListener((status) {
            if (status == AnimationStatus.completed) {
              widget.onCompleted?.call();
            }
          });
  }

  @override
  void didUpdateWidget(RecordButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Enabled again after a failure: shrink the red fill back to the button.
    if (widget.enabled && !oldWidget.enabled) _controller.reverse();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _measure() {
    final box = context.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return;
    final Size screen = MediaQuery.sizeOf(context);
    final Offset center = box.localToGlobal(box.size.center(Offset.zero));
    // screen pixels per design unit (the canvas is scaled to fit)
    final double unit = (box.localToGlobal(Offset(box.size.width, 0)) -
                box.localToGlobal(Offset.zero))
            .distance /
        box.size.width;
    final double reach = [
      center.distance,
      (center - Offset(screen.width, 0)).distance,
      (center - Offset(0, screen.height)).distance,
      (center - Offset(screen.width, screen.height)).distance,
    ].reduce(math.max);
    final double dotRadius = (widget.size - 16) / 2 * unit;
    _maxScale = reach / dotRadius + 0.5;
  }

  void _start() {
    if (!widget.enabled) return;
    _measure();
    _controller.forward();
  }

  void _release() {
    if (_controller.status != AnimationStatus.completed) {
      _controller.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => _start(),
      onTapUp: (_) => _release(),
      onTapCancel: _release,
      child: Container(
        width: widget.size,
        height: widget.size,
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.red, width: 3),
          boxShadow: [
            BoxShadow(
              color: AppColors.red.withValues(alpha: 0.5),
              blurRadius: 24,
              spreadRadius: 2,
            ),
          ],
        ),
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            final double t = Curves.easeIn.transform(_controller.value);
            return Transform.scale(
              scale: 1 + (_maxScale - 1) * t,
              child: child,
            );
          },
          child: const DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.red,
            ),
          ),
        ),
      ),
    );
  }
}
