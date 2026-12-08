import 'package:flutter/animation.dart';
import 'package:moni_on_robot_display/core/animation/animated_cubit.dart';
import 'package:moni_on_robot_display/onboarding and connection/cubits/successful_connect_state.dart';

class SuccessfulConnectCubit extends AnimatedCubit<SuccessfulConnectState> {
  late final AnimationController _draw;
  late final AnimationController _signal;

  SuccessfulConnectCubit() : super(const SuccessfulConnectState()) {
    _draw = createController(const Duration(milliseconds: 3000));
    _signal = createController(const Duration(seconds: 4));
    _draw.addListener(_publish);
    _signal.addListener(_publish);
    _draw.repeat();
    _signal.repeat();
  }

  void _publish() => emit(
        SuccessfulConnectState(draw: _draw.value, signal: _signal.value),
      );
}
