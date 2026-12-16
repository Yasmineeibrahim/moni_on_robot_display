import 'package:moni_on_robot_display/core/animation/loop_cubit.dart';

class GlowBorderCubit extends LoopCubit<double> {
  GlowBorderCubit()
      : super(const Duration(seconds: 4), (progress) => progress);
}
