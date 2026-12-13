import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:moni_on_robot_display/app_colors.dart';

/// One choice of a small red pill switch: filled when selected.
class AreaModePill extends StatelessWidget {
  final String text;
  final bool selected;
  final VoidCallback onTap;

  const AreaModePill({
    super.key,
    required this.text,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 12),
        decoration: BoxDecoration(
          color: selected ? AppColors.red : AppColors.white,
          border: Border.all(color: AppColors.red, width: 2),
          borderRadius: BorderRadius.circular(40),
        ),
        child: Text(
          text,
          style: GoogleFonts.inter(
            fontSize: 22,
            fontWeight: FontWeight.w600,
            color: selected ? AppColors.white : AppColors.red,
          ),
        ),
      ),
    );
  }
}
