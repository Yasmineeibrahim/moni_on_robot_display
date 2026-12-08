import 'package:flutter/animation.dart';
import 'package:moni_on_robot_display/core/animation/animated_cubit.dart';
import 'package:moni_on_robot_display/custom widgets/robot_id_tag/cubit/robot_id_tag_state.dart';

class RobotIdTagCubit extends AnimatedCubit<RobotIdTagState> {
  late final AnimationController _intro;
  late final AnimationController _loop;

  RobotIdTagCubit() : super(const RobotIdTagState()) {
    _intro = createController(const Duration(milliseconds: 1800));
    _loop = createController(const Duration(milliseconds: 3200));

    _intro.addListener(_publish);
    _loop.addListener(_publish);
    _intro.addStatusListener((status) {
      if (status == AnimationStatus.completed) _loop.repeat();
    });
    _intro.forward();
  }

  void _publish() => emit(RobotIdTagState(
        intro: _intro.value,
        loop: _loop.value,
        looping: _intro.isCompleted,
      ));
}
