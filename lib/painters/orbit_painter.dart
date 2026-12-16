import 'package:flutter/material.dart';
import 'package:moni_on_robot_display/app_colors.dart';

class OrbitPainter extends CustomPainter {
  final Offset center;

  OrbitPainter({required this.center});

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

    final Paint line = Paint()
      ..color = AppColors.black.withValues(alpha: 0.10)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(-0.35);
    final Rect inner = Rect.fromCenter(
      center: Offset.zero,
      width: 640,
      height: 440,
    );
    final Rect outer = Rect.fromCenter(
      center: Offset.zero,
      width: 940,
      height: 660,
    );
    canvas.drawOval(inner, line);
    canvas.drawOval(outer, line);
    canvas.restore();

    canvas.drawCircle(
      center + const Offset(-262, -76),
      16,
      Paint()
        ..color = AppColors.red.withValues(alpha: 0.35)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
    );
    canvas.drawCircle(
      center + const Offset(-262, -76),
      8,
      Paint()..color = AppColors.red,
    );
    canvas.drawCircle(
      center + const Offset(286, -112),
      6,
      Paint()..color = AppColors.textDark,
    );
  }

  @override
  bool shouldRepaint(OrbitPainter old) => old.center != center;
}
