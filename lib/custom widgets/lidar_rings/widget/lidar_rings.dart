import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:moni_on_robot_display/app_colors.dart';
import 'package:moni_on_robot_display/custom widgets/lidar_rings/cubit/lidar_rings_cubit.dart';
import 'package:moni_on_robot_display/custom widgets/lidar_rings/cubit/lidar_rings_state.dart';

class LidarRings extends StatelessWidget {
  const LidarRings({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => LidarRingsCubit(),
      child: RepaintBoundary(
        child: SizedBox(
          width: LidarRingsState.boxWidth,
          height: LidarRingsState.boxHeight,
          child: BlocBuilder<LidarRingsCubit, LidarRingsState>(
            builder: (context, state) {
              // (line width, color, blur, fill) for each glowing layer
              final List<(double, Color, double, Gradient?)> layers = [
                (
                  0,
                  AppColors.red,
                  10,
                  RadialGradient(
                    colors: [
                      AppColors.red.withValues(alpha: 0),
                      AppColors.red.withValues(alpha: 0.35),
                    ],
                    stops: const [0.4, 1],
                  ),
                ),
                (18, AppColors.red.withValues(alpha: 0.5), 16, null),
                (9, AppColors.red.withValues(alpha: 0.5), 5, null),
                (6, AppColors.red, 0, null),
                (2, AppColors.white.withValues(alpha: 0.9), 0, null),
              ];

              return Stack(
                clipBehavior: Clip.none,
                children: [
                  for (final LidarRing ring in state.rings)
                    Positioned(
                      left: (LidarRingsState.boxWidth - ring.width) / 2,
                      top: ring.centerY - ring.height / 2,
                      width: ring.width,
                      height: ring.height,
                      child: Opacity(
                        opacity: ring.opacity,
                        child: Stack(
                          alignment: Alignment.center,
                          clipBehavior: Clip.none,
                          children: [
                            for (final layer in layers)
                              ImageFiltered(
                                enabled: layer.$3 > 0,
                                imageFilter: ImageFilter.blur(
                                  sigmaX: layer.$3,
                                  sigmaY: layer.$3,
                                ),
                                child: Container(
                                  width: ring.width,
                                  height: ring.height,
                                  decoration: BoxDecoration(
                                    gradient: layer.$4,
                                    border: layer.$1 == 0
                                        ? null
                                        : Border.all(
                                            color: layer.$2,
                                            width: layer.$1,
                                          ),
                                    borderRadius: BorderRadius.all(
                                      Radius.elliptical(
                                        ring.width / 2,
                                        ring.height / 2,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
