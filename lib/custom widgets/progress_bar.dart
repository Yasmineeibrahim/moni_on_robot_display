import 'package:flutter/material.dart';
import 'package:moni_on_robot_display/app_colors.dart';

class AppProgressBar extends StatelessWidget {
  /// 0..1, or null while working with no known percentage (a moving bar).
  final double? value;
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
    final double? known = value;
    if (known == null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(height / 2),
        child: LinearProgressIndicator(
          minHeight: height,
          color: AppColors.red,
          backgroundColor: trackColor,
        ),
      );
    }

    return TweenAnimationBuilder<double>(
      tween: Tween(end: known.clamp(0.0, 1.0)),
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeOut,
      builder: (context, fill, _) => Container(
        width: double.infinity, // or an empty bar would have no width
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
