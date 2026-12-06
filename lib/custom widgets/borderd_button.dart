import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:moni_on_robot_display/app_colors.dart';

class BorderedButton extends StatelessWidget {
  final String text;
  final VoidCallback? onTap;
  final double? width;

  /// Optional icon shown before the text.
  final Widget? icon;

  const BorderedButton({
    super.key,
    required this.text,
    this.onTap,
    this.width,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: width,
        alignment: width == null ? null : Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 42, vertical: 16),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.red, width: 2),
          borderRadius: BorderRadius.circular(40),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[icon!, const SizedBox(width: 16)],
            Text(
              text,
              style: GoogleFonts.inter(
                fontSize: 24,
                fontWeight: FontWeight.w600,
                color: AppColors.black,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
