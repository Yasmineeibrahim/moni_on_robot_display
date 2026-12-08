import 'package:moni_on_robot_display/core/animation/loop_cubit.dart';
import 'package:moni_on_robot_display/custom widgets/live_gauge/cubit/live_gauge_state.dart';

class LiveGaugeCubit extends LoopCubit<LiveGaugeState> {
  LiveGaugeCubit() : super(const Duration(seconds: 4), LiveGaugeState.at);
}
