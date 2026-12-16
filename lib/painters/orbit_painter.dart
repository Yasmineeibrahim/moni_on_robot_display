import 'dart:math';

import 'package:flutter/material.dart';
import 'package:moni_on_robot_display/app_colors.dart';

class OrbitPainter extends CustomPainter {
  final Offset center;
  final double progress;

  OrbitPainter({required this.center, required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawCircle(
      center,
      360,
      Paint()
        ..shader = RadialGradient(
          colors: [
            AppColors.red.withValues(alpha: 0.10),
            AppColors.red.withValues(alpha: 0),
          ],
        ).createShader(Rect.fromCircle(center: center, radius: 360)),
    );

    final double turn = progress * 2 * pi;
    _ring(canvas, 640, 440, -0.35 + turn);
    _ring(canvas, 940, 660, -0.35 - turn);

    final Offset red = _onRing(640, 440, -0.35 + turn, pi + turn * 2);
    final Offset dark = _onRing(640, 440, -0.35 + turn, turn * 2);
    canvas.drawCircle(
      red,
      16,
      Paint()
        ..color = AppColors.red.withValues(alpha: 0.35)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
    );
    canvas.drawCircle(red, 8, Paint()..color = AppColors.red);
    canvas.drawCircle(dark, 6, Paint()..color = AppColors.textDark);
  }

  void _ring(Canvas canvas, double width, double height, double angle) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(angle);
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: width, height: height),
      Paint()
        ..color = AppColors.black.withValues(alpha: 0.10)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
    canvas.restore();
  }

  Offset _onRing(double width, double height, double angle, double at) {
    final double x = cos(at) * width / 2;
    final double y = sin(at) * height / 2;
    return center +
        Offset(
          x * cos(angle) - y * sin(angle),
          x * sin(angle) + y * cos(angle),
        );
  }

  @override
  bool shouldRepaint(OrbitPainter old) =>
      old.center != center || old.progress != progress;
}
