import 'dart:math' as math;

import 'package:flutter/animation.dart';
import 'package:moni_on_robot_display/core/animation/animated_cubit.dart';
import 'package:moni_on_robot_display/custom widgets/record_button/cubit/record_button_state.dart';

/// Press and hold: the red dot grows until it fills the screen, then
/// [onCompleted] fires. Letting go early shrinks it back.
class RecordButtonCubit extends AnimatedCubit<RecordButtonState> {
  final double size;
  VoidCallback? onCompleted;
  late final AnimationController _controller;

  RecordButtonCubit({
    required this.size,
    required Duration holdDuration,
    required bool enabled,
    this.onCompleted,
  }) : super(RecordButtonState(enabled: enabled)) {
    _controller = createController(holdDuration)
      ..addListener(
        () => emit(state.copyWith(progress: _controller.value)),
      )
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed) onCompleted?.call();
      });
  }

  /// Starts filling. [center] is the button centre on screen, [unit] the
  /// screen pixels per design unit (the canvas is scaled to fit).
  void start({
    required Size screen,
    required Offset center,
    required double unit,
  }) {
    if (!state.enabled) return;
    final double reach = [
      center.distance,
      (center - Offset(screen.width, 0)).distance,
      (center - Offset(0, screen.height)).distance,
      (center - Offset(screen.width, screen.height)).distance,
    ].reduce(math.max);
    final double dotRadius = (size - 16) / 2 * unit;
    emit(state.copyWith(maxScale: reach / dotRadius + 0.5));
    _controller.forward();
  }

  void release() {
    if (_controller.status != AnimationStatus.completed) {
      _controller.reverse();
    }
  }

  /// Enabled again after a failure: shrink the red fill back to the button.
  void setEnabled(bool enabled) {
    if (enabled == state.enabled) return;
    emit(state.copyWith(enabled: enabled));
    if (enabled) _controller.reverse();
  }
}
