import 'package:flutter/animation.dart';
import 'package:moni_on_robot_display/core/animation/animated_cubit.dart';
import 'package:moni_on_robot_display/custom widgets/top_bar/cubit/top_bar_state.dart';

/// Opens and closes the row of chips next to the menu icon.
class TopBarCubit extends AnimatedCubit<TopBarState> {
  late final AnimationController _controller;

  TopBarCubit() : super(const TopBarState()) {
    _controller = createController(const Duration(milliseconds: 450))
      ..addListener(
        () => emit(TopBarState(
          value: _controller.value,
          closing: _controller.status == AnimationStatus.reverse,
        )),
      );
  }

  void toggle() {
    if (_controller.status == AnimationStatus.forward ||
        _controller.status == AnimationStatus.completed) {
      _controller.reverse();
    } else {
      _controller.forward();
    }
  }
}
