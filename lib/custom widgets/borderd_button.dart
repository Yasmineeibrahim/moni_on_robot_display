import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:moni_on_robot_display/app_colors.dart';

class BorderedButton extends StatelessWidget {
  final String text;
  final VoidCallback? onTap;

  const BorderedButton({super.key, required this.text, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 42, vertical: 16),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.red, width: 2),
          borderRadius: BorderRadius.circular(40),
        ),
        child: Text(
          text,
          style: GoogleFonts.inter(
            fontSize: 24,
            fontWeight: FontWeight.w600,
            color: AppColors.black,
          ),
        ),
      ),
    );
  }
}
