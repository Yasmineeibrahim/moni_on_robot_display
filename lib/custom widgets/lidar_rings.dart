import 'dart:ui';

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

  // one elliptical outline, optionally blurred and/or filled
  Widget outline({
    required double width,
    required double height,
    required double lineWidth,
    required Color color,
    double blur = 0,
    Gradient? fill,
  }) {
    final Widget shape = Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        gradient: fill,
        border:
            lineWidth == 0 ? null : Border.all(color: color, width: lineWidth),
        borderRadius: BorderRadius.all(
          Radius.elliptical(width / 2, height / 2),
        ),
      ),
    );
    if (blur == 0) return shape;
    return ImageFiltered(
      imageFilter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
      child: shape,
    );
  }

  // t goes from 0 (behind the lidar) to 1 (gone)
  Widget buildRing(double t) {
    final double width = 400 - 220 * t; // big -> small
    final double height = width * 0.25;
    final double centerY = 275 - 195 * t; // bottom -> top
    // smooth fade in, smooth fade out
    final double fadeIn = Curves.easeInOut.transform((t / 0.12).clamp(0, 1));
    final double fadeOut =
        Curves.easeInOut.transform(((1 - t) / 0.88).clamp(0, 1));
    final double opacity = fadeIn * fadeOut;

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
            // soft inner fill (gives the ring some volume)
            outline(
              width: width,
              height: height,
              lineWidth: 0,
              color: AppColors.red,
              blur: 10,
              fill: RadialGradient(
                colors: [
                  AppColors.red.withValues(alpha: 0),
                  AppColors.red.withValues(alpha: 0.35),
                ],
                stops: const [0.4, 1],
              ),
            ),
            // wide blurred glow
            outline(
              width: width,
              height: height,
              lineWidth: 18,
              color: AppColors.red.withValues(alpha: 0.5),
              blur: 16,
            ),
            // tighter blurred glow
            outline(
              width: width,
              height: height,
              lineWidth: 9,
              color: AppColors.red.withValues(alpha: 0.5),
              blur: 5,
            ),
            // thick red core
            outline(
              width: width,
              height: height,
              lineWidth: 6,
              color: AppColors.red,
            ),
            // white line inside the core
            outline(
              width: width,
              height: height,
              lineWidth: 2,
              color: AppColors.white.withValues(alpha: 0.9),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // RepaintBoundary: only the rings are redrawn each frame, not the whole screen
    return RepaintBoundary(
      child: SizedBox(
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
      ),
    );
  }
}
