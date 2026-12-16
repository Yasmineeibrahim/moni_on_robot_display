import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:moni_on_robot_display/app_colors.dart';

class GlowBorderPainter extends CustomPainter {
  static const int _lights = 2;
  static const int _steps = 24;
  static const double _length = 0.28;

  final double progress;
  final double radius;

  GlowBorderPainter({required this.progress, required this.radius});

  @override
  void paint(Canvas canvas, Size size) {
    final RRect border = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    );
    canvas.drawRRect(
      border,
      Paint()
        ..color = AppColors.red.withValues(alpha: 0.18)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );

    final PathMetric edge = (Path()..addRRect(border)).computeMetrics().first;
    final double step = edge.length * _length / _steps;

    for (int light = 0; light < _lights; light++) {
      final double head = (progress + light / _lights) * edge.length;
      for (int i = 0; i < _steps; i++) {
        final double strength = (i + 1) / _steps;
        final double start = (head - (_steps - i) * step) % edge.length;
        final Path piece = edge.extractPath(start, start + step + 0.3);
        if (start + step + 0.3 > edge.length) {
          piece.addPath(
            edge.extractPath(0, start + step + 0.3 - edge.length),
            Offset.zero,
          );
        }
        canvas.drawPath(
          piece,
          Paint()
            ..color = AppColors.red.withValues(alpha: 0.55 * strength)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 10 * strength
            ..strokeCap = StrokeCap.butt
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
        );
        canvas.drawPath(
          piece,
          Paint()
            ..color = AppColors.red.withValues(alpha: strength)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3.5,
        );
      }
    }
  }

  @override
  bool shouldRepaint(GlowBorderPainter old) =>
      old.progress != progress || old.radius != radius;
}
