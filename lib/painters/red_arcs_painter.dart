import 'dart:math';

import 'package:flutter/material.dart';
import 'package:moni_on_robot_display/app_colors.dart';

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
    drawArc(canvas, radius, rotation - pi * 0.5);
    drawArc(canvas, radius, rotation + pi * 0.5);
    canvas.restore();
  }

  @override
  bool shouldRepaint(RedArcsPainter oldDelegate) =>
      oldDelegate.rotation != rotation;
}
