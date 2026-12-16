import 'package:moni_on_robot_display/core/animation/loop_cubit.dart';

class OrbitRingsCubit extends LoopCubit<double> {
  OrbitRingsCubit()
      : super(const Duration(seconds: 30), (progress) => progress);
}
