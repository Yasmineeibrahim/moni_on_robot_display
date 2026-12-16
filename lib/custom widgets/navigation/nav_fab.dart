import 'package:flutter/material.dart';
import 'package:moni_on_robot_display/app_colors.dart';

/// A round floating button beside the bottom bar: a white shell around a
/// light grey circle. It is never filled red, which marks a selected item.
class NavFab extends StatelessWidget {
  final Widget icon;
  final VoidCallback? onTap;

  const NavFab({super.key, required this.icon, this.onTap});

  static const double size = 88;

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
          color: AppColors.white.withValues(alpha: 0.94),
          border: Border.all(color: const Color(0xFFE6E6EA), width: 1.2),
          boxShadow: [
            BoxShadow(
              color: AppColors.black.withValues(alpha: 0.10),
              blurRadius: 22,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: DecoratedBox(
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: Color(0xFFF4F4F6),
          ),
          child: Center(child: icon),
        ),
      ),
    );
  }
}
