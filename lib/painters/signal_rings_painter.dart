import 'package:flutter/material.dart';

/// Flat glass rings that grow out of the lidar one after another, fading in
/// at the start and out as they reach the edge. Their bottoms stay near the
/// lidar so they look like they sit on the same 3D plane.
class SignalRingsPainter extends CustomPainter {
  final double t;

  SignalRingsPainter(this.t);

  static const int count = 4;
  static const double centerX = 545;
  static const double bottomY = 500; // lidar top, where the rings start
  static const double minWidth = 300;
  static const double maxWidth = 900;
  static const double flatten = 0.47; // height / width (perspective)

  @override
  void paint(Canvas canvas, Size size) {
    const Color red = Color(0xFFE3141B);

    for (int i = 0; i < count; i++) {
      final double p = (t + i / count) % 1;
      final double grow = Curves.easeOut.transform(p);
      final double w = minWidth + (maxWidth - minWidth) * grow;
      final double h = w * flatten;
      // quick fade in, long fade out
      final double alpha =
          (p < 0.12 ? p / 0.12 : 1 - (p - 0.12) / 0.88).clamp(0.0, 1.0);

      final Rect r = Rect.fromLTWH(centerX - w / 2, bottomY - h, w, h);

      // thickness of the glass slab, a bit more for bigger (closer) rings
      final double depth = 10 + 10 * grow;
      final Rect low = r.shift(Offset(0, depth));

      // soft shadow cast on the floor under the ring
      canvas.drawOval(
        low.shift(Offset(0, depth * 0.8)),
        Paint()
          ..color = const Color(0xFF3A0508).withValues(alpha: 0.10 * alpha)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14),
      );

      // side wall: the lower rim joined to the upper rim
      // only the crescent visible below the top face (no overlap with it)
      final Path slab = Path.combine(
        PathOperation.union,
        Path.combine(
          PathOperation.union,
          Path()..addOval(r),
          Path()..addOval(low),
        ),
        Path()
          ..addRect(
            Rect.fromLTRB(r.left, r.center.dy, r.right, low.center.dy),
          ),
      );
      final Path side =
          Path.combine(PathOperation.difference, slab, Path()..addOval(r));
      canvas.drawPath(
        side,
        Paint()
          ..shader = LinearGradient(
            colors: [
              const Color(0xFFB30F15).withValues(alpha: 0.55 * alpha),
              red.withValues(alpha: 0.30 * alpha),
              const Color(0xFFB30F15).withValues(alpha: 0.55 * alpha),
            ],
          ).createShader(low),
      );
      // lower rim line
      canvas.drawOval(
        low,
        Paint()
          ..color = red.withValues(alpha: 0.55 * alpha)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );

      // glassy pink top face, stronger towards the rim
      canvas.drawOval(
        r,
        Paint()
          ..shader = RadialGradient(
            colors: [
              Colors.white.withValues(alpha: 0.35 * alpha),
              red.withValues(alpha: 0.06 * alpha),
              red.withValues(alpha: 0.26 * alpha),
            ],
            stops: const [0, 0.55, 1],
          ).createShader(r),
      );
      // blurred glow
      canvas.drawOval(
        r,
        Paint()
          ..color = red.withValues(alpha: 0.35 * alpha)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 8
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
      );
      // thin crisp rim
      canvas.drawOval(
        r,
        Paint()
          ..color = red.withValues(alpha: 0.9 * alpha)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
      // white highlight on the upper-left of the rim
      canvas.drawArc(
        r.deflate(3),
        3.14159 * 0.95,
        3.14159 * 0.6,
        false,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.85 * alpha)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(SignalRingsPainter old) => old.t != t;
}
