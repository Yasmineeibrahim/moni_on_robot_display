import 'dart:math';

import 'package:flutter/material.dart';
import 'package:moni_on_robot_display/app_colors.dart';

class GaugeArcPainter extends CustomPainter {
  final double radius;
  final double glow;

  GaugeArcPainter({required this.radius, required this.glow});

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
  bool shouldRepaint(GaugeArcPainter oldDelegate) => oldDelegate.glow != glow;
}
