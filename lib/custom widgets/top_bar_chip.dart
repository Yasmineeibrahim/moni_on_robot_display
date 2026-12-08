import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:moni_on_robot_display/app_colors.dart';

/// Round white status chip with an icon and an optional small label.
class TopBarChip extends StatelessWidget {
  final String? asset;

  /// Used instead of [asset] when the icon is not an image.
  final Widget? iconWidget;
  final String? label;
  final double iconSize;
  final VoidCallback? onTap;

  const TopBarChip({
    super.key,
    this.asset,
    this.iconWidget,
    this.label,
    this.iconSize = 36,
    this.onTap,
  });

  static const double size = 66;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.white,
          border:
              Border.all(color: AppColors.borderGrey.withValues(alpha: 0.6)),
          boxShadow: [
            BoxShadow(
              color: AppColors.black.withValues(alpha: 0.18),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            iconWidget ??
                Image.asset(asset!, width: iconSize, height: iconSize),
            if (label != null)
              Text(
                label!,
                style: GoogleFonts.inter(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  height: 1,
                  color: AppColors.black,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
