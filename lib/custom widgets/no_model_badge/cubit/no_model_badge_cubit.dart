import 'package:moni_on_robot_display/core/animation/loop_cubit.dart';

class NoModelBadgeCubit extends LoopCubit<double> {
  NoModelBadgeCubit()
      : super(const Duration(milliseconds: 2200), (progress) => progress);
}
