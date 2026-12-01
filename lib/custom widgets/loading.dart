import 'dart:math';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:moni_on_robot_display/app_colors.dart';

/// Glass rings around the robot. Every ring has two red arcs and all of
/// them spin and pulse together (used on the loading screen).
class LoadingRings extends StatefulWidget {
  const LoadingRings({super.key});

  static const double size = 600;

  @override
  State<LoadingRings> createState() => _LoadingRingsState();
}

class _LoadingRingsState extends State<LoadingRings>
    with SingleTickerProviderStateMixin {
  late final AnimationController controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 6),
  )..repeat();

  // full turns each ring makes in one 6 s loop (whole numbers keep the
  // loop seamless) and where each ring's arcs start
  static const List<int> turns = [1, 2, 3]; // outer, middle, inner
  static const List<double> diameters = [600, 460, 330];
  static const List<double> phases = [0, pi / 3, 2 * pi / 3];

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: SizedBox(
        width: LoadingRings.size,
        height: LoadingRings.size,
        child: AnimatedBuilder(
          animation: controller,
          builder: (context, child) {
            final double t = controller.value;
            // all rings pulse together (every 2 s)
            final double scale = 1 + 0.02 * sin(2 * pi * 3 * t);
            // each ring spins at its own speed from its own start angle
            double rotation(int i) => 2 * pi * turns[i] * t + phases[i];

            return Stack(
              alignment: Alignment.center,
              children: [
                // colour behind the glass so the blur is visible
                Image.asset('lib/assets/red-glow.png', width: 620),
                // frosted glass circles with their red loading arcs
                for (int i = 0; i < diameters.length; i++)
                  Transform.scale(
                    scale: scale,
                    child: SizedBox(
                      width: diameters[i],
                      height: diameters[i],
                      child: Stack(
                        children: [
                          ClipOval(
                            child: BackdropFilter(
                              filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                              child: Container(
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [
                                      AppColors.white.withValues(alpha: 0.55),
                                      AppColors.white.withValues(alpha: 0.15),
                                      AppColors.white.withValues(alpha: 0.40),
                                    ],
                                  ),
                                  border: Border.all(
                                    color: AppColors.white.withValues(
                                      alpha: 0.8,
                                    ),
                                    width: 1.5,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          CustomPaint(
                            size: Size.square(diameters[i]),
                            painter: RedArcsPainter(rotation: rotation(i)),
                          ),
                        ],
                      ),
                    ),
                  ),
                child!,
              ],
            );
          },
          child: Image.asset('lib/assets/image 7.png', height: 300),
        ),
      ),
    );
  }
}

/// Two red arcs on opposite sides of a circle that fade out at their ends.
class RedArcsPainter extends CustomPainter {
  final double rotation;

  RedArcsPainter({required this.rotation});

  static const double sweep = pi * 0.55;

  void drawArc(Canvas canvas, double radius, double startAngle) {
    canvas.save();
    canvas.rotate(startAngle);

    final Rect rect = Rect.fromCircle(center: Offset.zero, radius: radius);
    const SweepGradient fade = SweepGradient(
      startAngle: 0,
      endAngle: sweep,
      colors: [
        Color(0x00E3141B),
        AppColors.red,
        Color(0x00E3141B),
      ],
    );

    // blurred glow
    canvas.drawArc(
      rect,
      0,
      sweep,
      false,
      Paint()
        ..shader = fade.createShader(rect)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 12
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );

    // sharp line on top
    canvas.drawArc(
      rect,
      0,
      sweep,
      false,
      Paint()
        ..shader = fade.createShader(rect)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round,
    );

    canvas.restore();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final double radius = size.width / 2 - 4;

    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    drawArc(canvas, radius, rotation - pi * 0.5); // top right
    drawArc(canvas, radius, rotation + pi * 0.5); // bottom left
    canvas.restore();
  }

  @override
  bool shouldRepaint(RedArcsPainter oldDelegate) =>
      oldDelegate.rotation != rotation;
}
