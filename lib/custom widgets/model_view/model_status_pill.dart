import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:moni_on_robot_display/app_colors.dart';

class ModelStatusPill extends StatelessWidget {
  final bool ready;
  final double? progress;

  const ModelStatusPill({super.key, required this.ready, this.progress});

  @override
  Widget build(BuildContext context) {
    final Color color = ready
        ? const Color(0xFF2E9E5B)
        : progress != null
            ? const Color(0xFFF2A007)
            : AppColors.red;
    final String text = ready
        ? '3D model ready'
        : progress != null
            ? 'Downloading 3D model ${(progress! * 100).floor()}%'
            : 'Scan done – building the 3D model on the laptop';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: const Color(0xFFE6E6EA), width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 10),
          Text(
            text,
            style: GoogleFonts.inter(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppColors.textDark,
            ),
          ),
        ],
      ),
    );
  }
}
