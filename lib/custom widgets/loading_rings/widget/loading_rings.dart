import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:moni_on_robot_display/app_colors.dart';
import 'package:moni_on_robot_display/custom widgets/loading_rings/cubit/loading_rings_cubit.dart';
import 'package:moni_on_robot_display/custom widgets/loading_rings/cubit/loading_rings_state.dart';
import 'package:moni_on_robot_display/painters/red_arcs_painter.dart';

/// Glass rings around the robot. Every ring has two red arcs and all of
/// them spin and pulse together (used on the loading screen).
class LoadingRings extends StatelessWidget {
  const LoadingRings({super.key});

  static const double size = 600;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => LoadingRingsCubit(),
      child: RepaintBoundary(
        child: SizedBox(
          width: size,
          height: size,
          child: BlocBuilder<LoadingRingsCubit, LoadingRingsState>(
            builder: (context, state) {
              return Stack(
                alignment: Alignment.center,
                children: [
                  // colour behind the glass so the blur is visible
                  Image.asset('lib/assets/red-glow.png', width: 620),
                  // frosted glass circles with their red loading arcs
                  for (int i = 0; i < LoadingRingsState.diameters.length; i++)
                    Transform.scale(
                      scale: state.scale,
                      child: SizedBox(
                        width: LoadingRingsState.diameters[i],
                        height: LoadingRingsState.diameters[i],
                        child: Stack(
                          children: [
                            ClipOval(
                              child: BackdropFilter(
                                filter:
                                    ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                                child: Container(
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: [
                                        AppColors.white.withValues(alpha: 0.55),
                                        AppColors.white.withValues(alpha: 0.15),
                                        AppColors.white.withValues(alpha: 0.40),
                                      ],
                                    ),
                                    border: Border.all(
                                      color: AppColors.white.withValues(
                                        alpha: 0.8,
                                      ),
                                      width: 1.5,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            CustomPaint(
                              size: Size.square(LoadingRingsState.diameters[i]),
                              painter: RedArcsPainter(
                                rotation: state.rotations[i],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  Image.asset('lib/assets/image 7.png', height: 300),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
