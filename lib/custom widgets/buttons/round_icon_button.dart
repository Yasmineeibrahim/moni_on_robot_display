import 'package:flutter/material.dart';
import 'package:moni_on_robot_display/app_colors.dart';

/// A white circle with a red outline and a red icon.
class RoundIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const RoundIconButton({super.key, required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 46,
        height: 46,
        decoration: BoxDecoration(
          color: AppColors.white,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.red, width: 2),
        ),
        child: Icon(icon, color: AppColors.red, size: 26),
      ),
    );
  }
}
