import 'dart:math';

import 'package:moni_on_robot_display/core/animation/loop_cubit.dart';

/// Slow 8 s loop (0..1) that makes the dots drift and the robot bob.
class ConnectFailedCubit extends LoopCubit<double> {
  ConnectFailedCubit() : super(const Duration(seconds: 8), (t) => t);

  /// Vertical offset of the robot at loop position [t]: two small bobs a loop.
  static double bobOffset(double t) => 5 * sin(2 * pi * t * 2);
}
