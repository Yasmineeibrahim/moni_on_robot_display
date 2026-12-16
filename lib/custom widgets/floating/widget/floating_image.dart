import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:moni_on_robot_display/app_colors.dart';
import 'package:moni_on_robot_display/custom widgets/floating/cubit/floating_cubit.dart';

class FloatingImage extends StatelessWidget {
  final String asset;
  final double width;
  final double lift;

  const FloatingImage({
    super.key,
    required this.asset,
    required this.width,
    this.lift = 16,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => FloatingCubit(),
      child: RepaintBoundary(
        child: BlocBuilder<FloatingCubit, double>(
          builder: (context, progress) {
            final double wave = sin(progress * 2 * pi);

            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Transform.translate(
                  offset: Offset(0, wave * lift),
                  child: Transform.rotate(
                    angle: cos(progress * 2 * pi) * 0.015,
                    child: Image.asset(asset, width: width),
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  width: width * (0.46 + wave * 0.05),
                  height: 16,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(100),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.black.withValues(
                          alpha: 0.22 + wave * 0.06,
                        ),
                        blurRadius: 22,
                        spreadRadius: -2,
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
