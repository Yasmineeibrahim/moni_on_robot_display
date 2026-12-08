import 'package:flutter/widgets.dart';
import 'package:moni_on_robot_display/core/animation/animated_cubit.dart';

/// Runs one endless 0..1 loop and emits `toState(progress)` on every frame.
abstract class LoopCubit<S> extends AnimatedCubit<S> {
  final S Function(double progress) _toState;

  LoopCubit(Duration duration, S Function(double progress) toState)
      : _toState = toState,
        super(toState(0)) {
    final AnimationController controller = createController(duration);
    controller.addListener(() => emit(_toState(controller.value)));
    controller.repeat();
  }
}
