import 'package:moni_on_robot_display/core/animation/loop_cubit.dart';

class FloorPlanCubit extends LoopCubit<double> {
  FloorPlanCubit() : super(const Duration(seconds: 24), (turn) => turn);
}
