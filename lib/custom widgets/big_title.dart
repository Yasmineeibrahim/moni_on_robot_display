import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:moni_on_robot_display/app_colors.dart';

/// Huge page title, wider than the screen on purpose.
class BigTitle extends StatelessWidget {
  final String text;
  final double fontSize;

  const BigTitle(this.text, {super.key, this.fontSize = 285});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textAlign: TextAlign.center,
      maxLines: 1,
      softWrap: false,
      style: GoogleFonts.inter(
        fontSize: fontSize,
        fontWeight: FontWeight.w900,
        height: 1,
        letterSpacing: -5,
        color: AppColors.black.withValues(alpha: 0.6),
      ),
    );
  }
}
