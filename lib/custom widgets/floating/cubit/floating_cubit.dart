import 'package:moni_on_robot_display/core/animation/loop_cubit.dart';

class FloatingCubit extends LoopCubit<double> {
  FloatingCubit()
      : super(const Duration(seconds: 4), (progress) => progress);
}
