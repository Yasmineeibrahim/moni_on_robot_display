import 'package:flutter/material.dart';
import 'package:moni_on_robot_display/app_colors.dart';

// Red rings that come out of the lidar: they start wide, then rise,
// get smaller and fade out. Place it so the bottom-center of this
// box is on top of the lidar.
class LidarRings extends StatefulWidget {
  const LidarRings({super.key});

  @override
  State<LidarRings> createState() => _LidarRingsState();
}

class _LidarRingsState extends State<LidarRings>
    with SingleTickerProviderStateMixin {
  static const double boxWidth = 400;
  static const double boxHeight = 260;
  static const int ringCount = 3;

  late final AnimationController controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 3),
  )..repeat();

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  // one elliptical outline
  Widget outline(double width, double height, double lineWidth, double alpha) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        border: Border.all(
          color: AppColors.red.withValues(alpha: alpha),
          width: lineWidth,
        ),
        borderRadius: BorderRadius.all(
          Radius.elliptical(width / 2, height / 2),
        ),
      ),
    );
  }

  // t goes from 0 (at the lidar) to 1 (gone)
  Widget buildRing(double t) {
    final double width = 400 - 220 * t; // big -> small
    final double height = width * 0.25;
    final double centerY = 250 - 170 * t; // bottom -> top
    final double opacity = t < 0.15 ? t / 0.15 : (1 - t) / 0.85; // fade in, fade out

    return Positioned(
      left: (boxWidth - width) / 2,
      top: centerY - height / 2,
      width: width,
      height: height,
      child: Opacity(
        opacity: opacity,
        child: Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: [
            outline(width + 14, height + 14, 12, 0.15), // soft glow
            outline(width, height, 3, 1), // bright line
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: boxWidth,
      height: boxHeight,
      child: AnimatedBuilder(
        animation: controller,
        builder: (context, child) {
          return Stack(
            clipBehavior: Clip.none,
            children: [
              for (int i = 0; i < ringCount; i++)
                buildRing((controller.value + i / ringCount) % 1),
            ],
          );
        },
      ),
    );
  }
}
