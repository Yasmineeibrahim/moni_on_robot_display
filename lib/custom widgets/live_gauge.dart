import 'dart:math';

import 'package:flutter/material.dart';
import 'package:moni_on_robot_display/app_colors.dart';

class LiveGauge extends StatefulWidget {
  const LiveGauge({super.key});

  static const double size = 720;

  @override
  State<LiveGauge> createState() => _LiveGaugeState();
}

class _LiveGaugeState extends State<LiveGauge>
    with SingleTickerProviderStateMixin {
  static const double tickRadius = 318;
  static const double arcRadius = 308;
  static const int tickCount = 19;
  static const double firstAngle = 152;
  static const double lastAngle = 254;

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

  double scanLight(double distance) {
    if (distance.abs() >= 3) return 0;
    return 0.5 + 0.5 * cos(distance / 3 * pi);
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: controller,
        builder: (context, child) {
          final double wave = controller.value * 2 * pi;

          final double sway = 1 * sin(wave);
          final double needle = lastAngle + 5 * sin(wave) + 1.5 * sin(wave * 3);
          final double glow = 0.75 + 0.25 * sin(wave * 2);
          final double scan = controller.value * (tickCount + 8) - 4;

          // (angle, radius, length, thickness, brightness) of every tick
          final List<(double, double, double, double, double)> ticks = [
            for (int i = 0; i < tickCount; i++)
              (
                firstAngle + (lastAngle - firstAngle) * i / (tickCount - 1),
                tickRadius,
                i % 6 == 0 ? 40 : 28,
                i % 6 == 0 ? 13 : 10,
                0.75 + 0.25 * scanLight(i - scan),
              ),
            (needle + 4.5, tickRadius, 18, 8, 1),
            (needle + 0.5, arcRadius - 42, 22, 10, 1),
          ];

          return Transform.rotate(
            angle: rad(sway),
            child: SizedBox(
              width: LiveGauge.size,
              height: LiveGauge.size,
              child: Stack(
                children: [
                  CustomPaint(
                    size: const Size(LiveGauge.size, LiveGauge.size),
                    painter: _ArcPainter(radius: arcRadius, glow: glow),
                  ),
                  for (final tick in ticks)
                    Transform.rotate(
                      angle: rad(tick.$1),
                      child: SizedBox(
                        width: LiveGauge.size,
                        height: LiveGauge.size,
                        child: Padding(
                          padding: EdgeInsets.only(
                            left: LiveGauge.size / 2 + tick.$2,
                          ),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Opacity(
                              opacity: tick.$5,
                              child: Container(
                                width: tick.$3,
                                height: tick.$4,
                                decoration: BoxDecoration(
                                  color: AppColors.white,
                                  border: Border.all(
                                    color: AppColors.red,
                                    width: tick.$4 * 0.32,
                                  ),
                                  borderRadius:
                                      BorderRadius.circular(tick.$4 / 2),
                                  boxShadow: [
                                    const BoxShadow(
                                      color: AppColors.red,
                                      blurRadius: 5,
                                      spreadRadius: 1,
                                    ),
                                    BoxShadow(
                                      color:
                                          AppColors.red.withValues(alpha: 0.6),
                                      blurRadius: 14,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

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
