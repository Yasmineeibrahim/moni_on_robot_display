import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:moni_on_robot_display/custom widgets/floor_plan_3d/cubit/floor_plan_cubit.dart';
import 'package:moni_on_robot_display/painters/floor_painter.dart';

class FloorPlan3D extends StatelessWidget {
  final bool wholeArea;

  const FloorPlan3D({super.key, required this.wholeArea});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => FloorPlanCubit(),
      child: RepaintBoundary(
        child: TweenAnimationBuilder<double>(
          tween: Tween(end: wholeArea ? 1 : 0),
          duration: const Duration(milliseconds: 600),
          curve: Curves.easeInOut,
          builder: (context, whole, _) => BlocBuilder<FloorPlanCubit, double>(
            builder: (context, spin) => CustomPaint(
              size: Size.infinite,
              painter: FloorPainter(spin, whole),
            ),
          ),
        ),
      ),
    );
  }
}
