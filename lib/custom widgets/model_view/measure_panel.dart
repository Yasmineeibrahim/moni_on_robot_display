import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:moni_on_robot_display/app_colors.dart';
import 'package:moni_on_robot_display/models/scan_output.dart';

class MeasurePanel extends StatelessWidget {
  final ScanOutput output;

  const MeasurePanel({super.key, required this.output});

  @override
  Widget build(BuildContext context) {
    final List<(String, String)> stats = [
      ('Length', '${output.widthM.toStringAsFixed(2)} m'),
      ('Width', '${output.depthM.toStringAsFixed(2)} m'),
      ('Area', '${output.areaM2.toStringAsFixed(1)} m²'),
      ('Walls', '${output.wallLengthM.toStringAsFixed(1)} m'),
    ];

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(34),
        border: Border.all(color: const Color(0xFFE6E6EA), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withValues(alpha: 0.10),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          for (final (String, String) stat in stats)
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    stat.$2,
                    style: GoogleFonts.inter(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      color: AppColors.red,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    stat.$1,
                    style: GoogleFonts.inter(
                      fontSize: 18,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFF6B6B6B),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
