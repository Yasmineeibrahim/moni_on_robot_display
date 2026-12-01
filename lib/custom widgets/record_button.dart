import 'package:flutter/material.dart';
import 'package:moni_on_robot_display/app_colors.dart';

/// Round red record button with a glow.
class RecordButton extends StatelessWidget {
  final VoidCallback? onTap;
  final double size;

  const RecordButton({super.key, this.onTap, this.size = 120});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.red, width: 3),
          boxShadow: [
            BoxShadow(
              color: AppColors.red.withValues(alpha: 0.5),
              blurRadius: 24,
              spreadRadius: 2,
            ),
          ],
        ),
        child: const DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.red,
          ),
        ),
      ),
    );
  }
}
