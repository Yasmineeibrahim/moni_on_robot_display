import 'package:moni_on_robot_display/core/animation/loop_cubit.dart';
import 'package:moni_on_robot_display/custom widgets/lidar_rings/cubit/lidar_rings_state.dart';

class LidarRingsCubit extends LoopCubit<LidarRingsState> {
  LidarRingsCubit() : super(const Duration(seconds: 3), LidarRingsState.at);
}
