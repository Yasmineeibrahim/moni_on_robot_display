import 'package:moni_on_robot_display/core/animation/loop_cubit.dart';

class CameraOfflineCubit extends LoopCubit<double> {
  CameraOfflineCubit()
      : super(const Duration(seconds: 2), (progress) => progress);
}
