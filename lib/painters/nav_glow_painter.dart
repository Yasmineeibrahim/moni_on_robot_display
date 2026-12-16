import 'package:flutter/material.dart';
import 'package:moni_on_robot_display/app_colors.dart';

/// The light above the selected item of the bottom bar: a red line at the top
/// edge and a soft cone widening downwards.
class NavGlowPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final Rect area = Offset.zero & size;
    final Path cone = Path()
      ..moveTo(size.width * 0.36, 0)
      ..lineTo(size.width * 0.64, 0)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(
      cone,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            const Color(0xFFA5A5A5).withValues(alpha: 0.5),
            const Color(0xFF020000).withValues(alpha: 0.1),
          ],
        ).createShader(area),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * 0.34, 0, size.width * 0.32, 5),
        const Radius.circular(3),
      ),
      Paint()..color = AppColors.red,
    );
  }

  @override
  bool shouldRepaint(NavGlowPainter old) => false;
}
