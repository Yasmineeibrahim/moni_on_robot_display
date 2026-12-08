import 'package:moni_on_robot_display/core/animation/loop_cubit.dart';
import 'package:moni_on_robot_display/custom widgets/loading_rings/cubit/loading_rings_state.dart';

class LoadingRingsCubit extends LoopCubit<LoadingRingsState> {
  LoadingRingsCubit() : super(const Duration(seconds: 6), LoadingRingsState.at);
}
