import 'package:moni_on_robot_display/core/animation/loop_cubit.dart';

/// Slow turn of the floor plan. The state is the turn, 0..1.
class FloorPlanCubit extends LoopCubit<double> {
  FloorPlanCubit() : super(const Duration(seconds: 24), (turn) => turn);
}
