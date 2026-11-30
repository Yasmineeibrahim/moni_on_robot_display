import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:moni_on_robot_display/app_colors.dart';

// Filled pill button: red -> dark red gradient, white text.
class RedButton extends StatelessWidget {
  final String text;
  final VoidCallback? onTap;
  final double? width;

  const RedButton({super.key, required this.text, this.onTap, this.width});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: width,
        padding: const EdgeInsets.symmetric(horizontal: 42, vertical: 15),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppColors.red, AppColors.darkRed],
          ),
          border: Border.all(color: AppColors.darkRed, width: 1.5),
          borderRadius: BorderRadius.circular(40),
        ),
        child: Text(
          text,
          style: GoogleFonts.inter(
            fontSize: 24,
            fontWeight: FontWeight.w600,
            color: AppColors.white,
          ),
        ),
      ),
    );
  }
}
