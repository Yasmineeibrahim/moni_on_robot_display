import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:moni_on_robot_display/app_colors.dart';
import 'package:moni_on_robot_display/custom widgets/no_model_badge/cubit/no_model_badge_cubit.dart';

class NoModelBadge extends StatelessWidget {
  final String text;

  const NoModelBadge({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => NoModelBadgeCubit(),
      child: BlocBuilder<NoModelBadgeCubit, double>(
        builder: (context, progress) {
          final double wave = math.sin(progress * 2 * math.pi);
          return Transform.translate(
            offset: Offset(0, wave * 4),
            child: Container(
              padding: const EdgeInsets.fromLTRB(10, 8, 22, 8),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(40),
                border: Border.all(
                  color:
                      AppColors.red.withValues(alpha: 0.25 + 0.2 * wave.abs()),
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.red
                        .withValues(alpha: 0.10 + 0.08 * wave.abs()),
                    blurRadius: 18,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 44,
                    height: 44,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        for (int i = 0; i < 2; i++)
                          _ring((progress + i / 2) % 1),
                        Container(
                          width: 30,
                          height: 30,
                          decoration: const BoxDecoration(
                            color: AppColors.red,
                            shape: BoxShape.circle,
                          ),
                          child: Transform.rotate(
                            angle: wave * 0.18,
                            child: const Icon(
                              Icons.cloud_off_rounded,
                              size: 18,
                              color: AppColors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    text,
                    style: GoogleFonts.inter(
                      fontSize: 19,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textDark,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _ring(double t) {
    final double size = 30 + 14 * t;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: AppColors.red.withValues(alpha: 0.6 * (1 - t)),
          width: 2,
        ),
      ),
    );
  }
}
