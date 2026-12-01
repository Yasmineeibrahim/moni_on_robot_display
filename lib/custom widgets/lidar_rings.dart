import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:moni_on_robot_display/app_colors.dart';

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

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: SizedBox(
        width: boxWidth,
        height: boxHeight,
        child: AnimatedBuilder(
          animation: controller,
          builder: (context, child) {
            // (line width, color, blur, fill) for each glowing layer
            final List<(double, Color, double, Gradient?)> layers = [
              (
                0,
                AppColors.red,
                10,
                RadialGradient(
                  colors: [
                    AppColors.red.withValues(alpha: 0),
                    AppColors.red.withValues(alpha: 0.35),
                  ],
                  stops: const [0.4, 1],
                ),
              ),
              (18, AppColors.red.withValues(alpha: 0.5), 16, null),
              (9, AppColors.red.withValues(alpha: 0.5), 5, null),
              (6, AppColors.red, 0, null),
              (2, AppColors.white.withValues(alpha: 0.9), 0, null),
            ];

            final List<Widget> rings = [];
            for (int i = 0; i < ringCount; i++) {
              final double t = (controller.value + i / ringCount) % 1;
              final double width = 400 - 220 * t;
              final double height = width * 0.25;
              final double centerY = 275 - 195 * t;
              final double fadeIn =
                  Curves.easeInOut.transform((t / 0.12).clamp(0, 1));
              final double fadeOut =
                  Curves.easeInOut.transform(((1 - t) / 0.88).clamp(0, 1));

              rings.add(
                Positioned(
                  left: (boxWidth - width) / 2,
                  top: centerY - height / 2,
                  width: width,
                  height: height,
                  child: Opacity(
                    opacity: fadeIn * fadeOut,
                    child: Stack(
                      alignment: Alignment.center,
                      clipBehavior: Clip.none,
                      children: [
                        for (final layer in layers)
                          ImageFiltered(
                            enabled: layer.$3 > 0,
                            imageFilter: ImageFilter.blur(
                              sigmaX: layer.$3,
                              sigmaY: layer.$3,
                            ),
                            child: Container(
                              width: width,
                              height: height,
                              decoration: BoxDecoration(
                                gradient: layer.$4,
                                border: layer.$1 == 0
                                    ? null
                                    : Border.all(
                                        color: layer.$2,
                                        width: layer.$1,
                                      ),
                                borderRadius: BorderRadius.all(
                                  Radius.elliptical(width / 2, height / 2),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              );
            }

            return Stack(clipBehavior: Clip.none, children: rings);
          },
        ),
      ),
    );
  }
}
