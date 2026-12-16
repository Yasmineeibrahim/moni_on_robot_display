import 'dart:math';

import 'package:moni_on_robot_display/core/animation/loop_cubit.dart';

class ConnectFailedCubit extends LoopCubit<double> {
  ConnectFailedCubit() : super(const Duration(seconds: 8), (t) => t);

  static double bobOffset(double t) => 5 * sin(2 * pi * t * 2);
}
