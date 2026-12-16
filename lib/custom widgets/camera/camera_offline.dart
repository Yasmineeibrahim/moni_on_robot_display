import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:moni_on_robot_display/app_colors.dart';
import 'package:moni_on_robot_display/custom widgets/camera/cubit/camera_offline_cubit.dart';

class CameraOffline extends StatelessWidget {
  final String message;

  const CameraOffline({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => CameraOfflineCubit(),
      child: ColoredBox(
        color: const Color(0xFF1B1B1E),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: 300,
              height: 300,
              child: BlocBuilder<CameraOfflineCubit, double>(
                builder: (context, progress) => Stack(
                  alignment: Alignment.center,
                  children: [
                    for (int i = 0; i < 3; i++)
                      Container(
                        width: 130 + 170 * ((progress + i / 3) % 1),
                        height: 130 + 170 * ((progress + i / 3) % 1),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.red.withValues(
                              alpha: 0.7 * (1 - (progress + i / 3) % 1),
                            ),
                            width: 3,
                          ),
                        ),
                      ),
                    Container(
                      width: 120,
                      height: 120,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.red,
                      ),
                      child: const Icon(
                        Icons.videocam_off_rounded,
                        size: 60,
                        color: AppColors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              message,
              style: GoogleFonts.inter(
                fontSize: 30,
                fontWeight: FontWeight.w700,
                color: AppColors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
