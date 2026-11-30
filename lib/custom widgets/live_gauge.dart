import 'dart:math';

import 'package:flutter/material.dart';
import 'package:moni_on_robot_display/app_colors.dart';

// Red neon gauge (ticks + arc) with a little movement so it feels live.
// Angles are in degrees: 0 = right, 90 = down (clockwise).
class LiveGauge extends StatefulWidget {
  const LiveGauge({super.key});

  // the widget is a square of this size; the gauge center is its middle
  static const double size = 720;

  @override
  State<LiveGauge> createState() => _LiveGaugeState();
}

class _LiveGaugeState extends State<LiveGauge>
    with SingleTickerProviderStateMixin {
  static const double tickRadius = 318; // where the ticks start
  static const double arcRadius = 308; // the thin arc
  static const int tickCount = 19;
  static const double firstAngle = 152; // bottom tick
  static const double lastAngle = 254; // top tick

  late final AnimationController controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 4),
  )..repeat();

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  double rad(double degrees) => degrees * pi / 180;

  // puts [child] at [angle], starting [radius] px from the center, pointing outward
  Widget atAngle(double angle, double radius, Widget child) {
    return Transform.rotate(
      angle: rad(angle),
      child: SizedBox(
        width: LiveGauge.size,
        height: LiveGauge.size,
        child: Padding(
          padding: EdgeInsets.only(left: LiveGauge.size / 2 + radius),
          child: Align(alignment: Alignment.centerLeft, child: child),
        ),
      ),
    );
  }

  // soft bell shape: 1 at the scan spot, smoothly down to 0 at 3 ticks away
  double scanLight(double distance) {
    if (distance.abs() >= 3) return 0;
    return 0.5 + 0.5 * cos(distance / 3 * pi);
  }

  // one glowing capsule: white inside, red outline, red glow
  Widget neonTick(double length, double thickness, double brightness) {
    return Opacity(
      opacity: brightness,
      child: Container(
        width: length,
        height: thickness,
        decoration: BoxDecoration(
          color: AppColors.white,
          border: Border.all(color: AppColors.red, width: thickness * 0.32),
          borderRadius: BorderRadius.circular(thickness / 2),
          boxShadow: [
            BoxShadow(
              color: AppColors.red,
              blurRadius: 5,
              spreadRadius: 1,
            ),
            BoxShadow(
              color: AppColors.red.withValues(alpha: 0.6),
              blurRadius: 14,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // RepaintBoundary: only the gauge is redrawn each frame, not the whole screen
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: controller,
        builder: (context, child) {
          final double wave =
              controller.value * 2 * pi; // one full cycle per loop

          final double sway = 1 * sin(wave); // whole gauge sways a little
          final double needle = lastAngle + 5 * sin(wave) + 1.5 * sin(wave * 3);
          final double glow = 0.75 + 0.25 * sin(wave * 2);
          // a bright spot that travels along the ticks, bottom -> top
          final double scan = controller.value * (tickCount + 8) - 4;

          return Transform.rotate(
            angle: rad(sway),
            child: SizedBox(
              width: LiveGauge.size,
              height: LiveGauge.size,
              child: Stack(
                children: [
                  // thin arc
                  CustomPaint(
                    size: const Size(LiveGauge.size, LiveGauge.size),
                    painter: _ArcPainter(radius: arcRadius, glow: glow),
                  ),

                  // ticks
                  for (int i = 0; i < tickCount; i++)
                    atAngle(
                      firstAngle +
                          (lastAngle - firstAngle) * i / (tickCount - 1),
                      tickRadius,
                      neonTick(
                        i % 6 == 0 ? 40 : 28, // every 6th tick is bigger
                        i % 6 == 0 ? 13 : 10,
                        0.75 + 0.25 * scanLight(i - scan),
                      ),
                    ),

                  // moving indicator: small tick outside + marker inside the arc
                  atAngle(needle + 4.5, tickRadius, neonTick(18, 8, 1)),
                  atAngle(needle + 0.5, arcRadius - 42, neonTick(22, 10, 1)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

// draws the thin neon arc
class _ArcPainter extends CustomPainter {
  final double radius;
  final double glow;

  _ArcPainter({required this.radius, required this.glow});

  double rad(double degrees) => degrees * pi / 180;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect = Rect.fromCircle(
      center: size.center(Offset.zero),
      radius: radius,
    );

    // main arc on the right side, fading out at the end
    final double start = rad(257);
    final double sweep = rad(68);
    final Shader fade = SweepGradient(
      startAngle: start,
      endAngle: start + sweep,
      colors: [AppColors.red, AppColors.red.withValues(alpha: 0.4)],
    ).createShader(rect);

    final Paint glowPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..color = AppColors.red.withValues(alpha: 0.7 * glow)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
    final Paint linePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..shader = fade;
    final Paint corePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round
      ..color = AppColors.white.withValues(alpha: 0.9);

    canvas.drawArc(rect, start, sweep, false, glowPaint);
    canvas.drawArc(rect, start, sweep, false, linePaint);
    canvas.drawArc(rect, start, sweep * 0.8, false, corePaint);

    // faint arc on the left, inside the ticks
    canvas.drawArc(
      rect,
      rad(200),
      rad(50),
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = AppColors.red.withValues(alpha: 0.35 * glow),
    );
  }

  @override
  bool shouldRepaint(_ArcPainter oldDelegate) => oldDelegate.glow != glow;
}
