import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:moni_on_robot_display/custom widgets/orbit_rings/cubit/orbit_rings_cubit.dart';
import 'package:moni_on_robot_display/painters/orbit_painter.dart';

class OrbitRings extends StatelessWidget {
  final Offset center;

  const OrbitRings({super.key, required this.center});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => OrbitRingsCubit(),
      child: RepaintBoundary(
        child: BlocBuilder<OrbitRingsCubit, double>(
          builder: (context, progress) => CustomPaint(
            painter: OrbitPainter(center: center, progress: progress),
          ),
        ),
      ),
    );
  }
}
