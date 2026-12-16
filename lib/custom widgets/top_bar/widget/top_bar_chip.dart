import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:moni_on_robot_display/app_colors.dart';

/// One rounded-square button of the top bar: a picture or widget, and an
/// optional small label under it.
class TopBarChip extends StatelessWidget {
  final String? asset;

  final Widget? iconWidget;
  final String? label;
  final Color labelColor;
  final double iconSize;
  final VoidCallback? onTap;
  final bool active;

  const TopBarChip({
    super.key,
    this.asset,
    this.iconWidget,
    this.label,
    this.labelColor = AppColors.black,
    this.iconSize = 36,
    this.onTap,
    this.active = false,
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
          borderRadius: BorderRadius.circular(22),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: active
                ? const [AppColors.red, AppColors.red]
                : const [AppColors.white, Color(0xFFF3F3F5)],
          ),
          border: Border.all(color: const Color(0xFFE6E6EA), width: 1.2),
          boxShadow: [
            BoxShadow(
              color: AppColors.black.withValues(alpha: 0.08),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            iconWidget ??
                Image.asset(
                  asset!,
                  width: iconSize,
                  height: iconSize,
                  color: active ? AppColors.white : null,
                ),
            if (label != null)
              Text(
                label!,
                style: GoogleFonts.inter(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  height: 1,
                  color: labelColor,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
