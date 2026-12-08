import 'package:flutter/material.dart';

/// A red circle that draws itself (first 55% of [t]), then a tick that is
/// written inside it.
class CheckPainter extends CustomPainter {
  final double t;

  CheckPainter(this.t);

  @override
  void paint(Canvas canvas, Size size) {
    final double circleT = Curves.easeInOut.transform((t / 0.55).clamp(0, 1));
    final double tickT =
        Curves.easeOut.transform(((t - 0.6) / 0.4).clamp(0, 1));

    final Rect rect = Offset.zero & size;
    final Path circle = Path()..addArc(rect.deflate(2), -1.5708, 6.28318);

    // soft fill + glow fade in with the circle
    canvas.drawCircle(
      rect.center,
      size.width / 2 - 2,
      Paint()
        ..color = const Color(0xFFE3141B).withValues(alpha: 0.25 * circleT),
    );
    canvas.drawCircle(
      rect.center,
      size.width / 2,
      Paint()
        ..color = const Color(0xFFE3141B).withValues(alpha: 0.3 * circleT)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );

    final Paint ring = Paint()
      ..color = const Color(0xFFE3141B)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    for (final m in circle.computeMetrics()) {
      canvas.drawPath(m.extractPath(0, m.length * circleT), ring);
    }

    final Path tick = Path()
      ..moveTo(size.width * 0.28, size.height * 0.52)
      ..lineTo(size.width * 0.44, size.height * 0.68)
      ..lineTo(size.width * 0.73, size.height * 0.35);
    final Paint tickPaint = Paint()
      ..color = const Color(0xFFE3141B)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    for (final m in tick.computeMetrics()) {
      canvas.drawPath(m.extractPath(0, m.length * tickT), tickPaint);
    }
  }

  @override
  bool shouldRepaint(CheckPainter old) => old.t != t;
}
