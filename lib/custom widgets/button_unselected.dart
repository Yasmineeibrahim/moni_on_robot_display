import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:moni_on_robot_display/app_colors.dart';

/// Option button in its unselected state: plain grey, no red outline.
class ButtonUnselected extends StatelessWidget {
  final String text;
  final String iconAsset;
  final VoidCallback? onTap;

  const ButtonUnselected({
    super.key,
    required this.text,
    required this.iconAsset,
    this.onTap,
  });

  static const double height = 78;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: height,
        padding: const EdgeInsets.symmetric(horizontal: 36),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFEDEDED), Color(0xFFD6D6D6)],
          ),
          borderRadius: BorderRadius.circular(40),
        ),
        child: Row(
          children: [
            Image.asset(iconAsset, width: 40, height: 40),
            Expanded(
              child: Text(
                text,
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                  color: AppColors.black,
                ),
              ),
            ),
            const Icon(Icons.chevron_right, size: 40, color: AppColors.black),
          ],
        ),
      ),
    );
  }
}
