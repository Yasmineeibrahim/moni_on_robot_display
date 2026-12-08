import 'package:flutter/material.dart';
import 'package:moni_on_robot_display/app_colors.dart';

class AppProgressBar extends StatelessWidget {
  final double value;
  final double height;
  final Color trackColor;

  const AppProgressBar({
    super.key,
    required this.value,
    this.height = 16,
    this.trackColor = const Color(0xFFE8E8E8),
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(end: value.clamp(0.0, 1.0)),
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeOut,
      builder: (context, fill, _) => Container(
        height: height,
        decoration: BoxDecoration(
          color: trackColor,
          borderRadius: BorderRadius.circular(height / 2),
        ),
        child: FractionallySizedBox(
          alignment: Alignment.centerLeft,
          widthFactor: fill,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.darkRed, AppColors.red],
              ),
              borderRadius: BorderRadius.circular(height / 2),
            ),
          ),
        ),
      ),
    );
  }
}
