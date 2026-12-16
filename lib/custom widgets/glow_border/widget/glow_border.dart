import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:moni_on_robot_display/custom widgets/glow_border/cubit/glow_border_cubit.dart';
import 'package:moni_on_robot_display/painters/glow_border_painter.dart';

class GlowBorder extends StatelessWidget {
  final double radius;
  final Widget child;

  const GlowBorder({super.key, required this.radius, required this.child});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => GlowBorderCubit(),
      child: RepaintBoundary(
        child: BlocBuilder<GlowBorderCubit, double>(
          builder: (context, progress) => CustomPaint(
            foregroundPainter: GlowBorderPainter(
              progress: progress,
              radius: radius,
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}
