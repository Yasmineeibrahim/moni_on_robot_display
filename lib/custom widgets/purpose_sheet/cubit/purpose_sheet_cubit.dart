import 'package:flutter/animation.dart';
import 'package:moni_on_robot_display/core/animation/animated_cubit.dart';

class PurposeSheetCubit extends AnimatedCubit<double> {
  PurposeSheetCubit() : super(0) {
    final AnimationController controller =
        createController(const Duration(milliseconds: 1100));
    controller.addListener(() => emit(controller.value));
    controller.forward();
  }

  static double reveal(double value, int index) => Interval(
        0.18 + index * 0.2,
        0.62 + index * 0.2,
        curve: Curves.easeOutBack,
      ).transform(value);
}
