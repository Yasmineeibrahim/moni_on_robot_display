import 'dart:math';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:moni_on_robot_display/app_colors.dart';
import 'package:moni_on_robot_display/models/area_viewport.dart';

/// The area being edited: its fill and outline, the length of every side,
/// the handles to drag, and red badges on the rulers that show how far each
/// edge is from the robot.
class AreaShapePainter extends CustomPainter {
  static const double cornerRadius = 15;
  static const double sideHandleRadius = 7;

  final AreaViewport view;

  /// Corners in metres from the robot.
  final List<Offset> corners;

  AreaShapePainter({required this.view, required this.corners});

  @override
  void paint(Canvas canvas, Size size) {
    if (corners.length < 3) return;
    final List<Offset> px = [for (final Offset c in corners) view.toPixel(c)];

    final Path path = Path()..addPolygon(px, true);
    canvas.drawPath(path, Paint()..color = AppColors.red.withValues(alpha: 0.16));
    canvas.drawPath(
      path,
      Paint()
        ..color = AppColors.red
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeJoin = StrokeJoin.round,
    );

    _rulerBadges(canvas);
    _sideLengths(canvas, px);

    for (int i = 0; i < px.length; i++) {
      final Offset mid = (px[i] + px[(i + 1) % px.length]) / 2;
      canvas.drawCircle(mid, sideHandleRadius, Paint()..color = AppColors.red);
    }
    for (final Offset p in px) {
      canvas.drawCircle(p, cornerRadius, Paint()..color = AppColors.white);
      canvas.drawCircle(
        p,
        cornerRadius - 1.5,
        Paint()
          ..color = AppColors.red
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4,
      );
    }
  }

  /// "1.20 m" on every side, just outside it.
  void _sideLengths(Canvas canvas, List<Offset> px) {
    double twiceArea = 0;
    for (int i = 0; i < px.length; i++) {
      final Offset a = px[i];
      final Offset b = px[(i + 1) % px.length];
      twiceArea += a.dx * b.dy - b.dx * a.dy;
    }

    for (int i = 0; i < px.length; i++) {
      final Offset a = px[i];
      final Offset b = px[(i + 1) % px.length];
      final Offset d = b - a;
      if (d.distance < 44) continue;

      final Offset outward = twiceArea > 0
          ? Offset(d.dy, -d.dx) / d.distance
          : Offset(-d.dy, d.dx) / d.distance;
      final double metres =
          (corners[(i + 1) % corners.length] - corners[i]).distance;
      _label(
        canvas,
        '${metres.toStringAsFixed(2)} m',
        (a + b) / 2 + outward * 26,
      );
    }
  }

  void _label(Canvas canvas, String text, Offset center) {
    final TextPainter painter = _painter(text, 13, AppColors.red);
    final Rect box = Rect.fromCenter(
      center: center,
      width: painter.width + 14,
      height: painter.height + 6,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(box, const Radius.circular(10)),
      Paint()..color = AppColors.white.withValues(alpha: 0.9),
    );
    painter.paint(canvas, box.topLeft + const Offset(7, 3));
  }

  /// Red pills on the rulers at the area's four extremes.
  void _rulerBadges(Canvas canvas) {
    double minX = corners.first.dx, maxX = minX;
    double minY = corners.first.dy, maxY = minY;
    for (final Offset c in corners) {
      minX = min(minX, c.dx);
      maxX = max(maxX, c.dx);
      minY = min(minY, c.dy);
      maxY = max(maxY, c.dy);
    }

    for (final double y in [maxY, minY]) {
      _badge(
        canvas,
        '${y.abs().toStringAsFixed(2)} m',
        Offset(view.verticalRulerX - 20, view.toPixel(Offset(0, y)).dy),
        rotate: false,
      );
    }
    for (final double x in [minX, maxX]) {
      _badge(
        canvas,
        '${x.abs().toStringAsFixed(2)} m',
        Offset(view.toPixel(Offset(x, 0)).dx, view.horizontalRulerY + 16),
        rotate: true,
      );
    }
  }

  void _badge(Canvas canvas, String text, Offset at, {required bool rotate}) {
    final TextPainter painter = _painter(text, 11, AppColors.white);
    final Rect pill = Rect.fromCenter(
      center: Offset.zero,
      width: painter.width + 14,
      height: painter.height + 6,
    );

    canvas.save();
    canvas.translate(at.dx, at.dy);
    if (rotate) {
      canvas.rotate(-pi / 2);
      canvas.translate(-pill.width / 2, 0); // hangs below the ruler
    } else {
      canvas.translate(-pill.width / 2, 0); // sits left of the ruler
    }
    canvas.drawRRect(
      RRect.fromRectAndRadius(pill, const Radius.circular(9)),
      Paint()..color = AppColors.red,
    );
    painter.paint(canvas, Offset(-painter.width / 2, -painter.height / 2));
    canvas.restore();
  }

  TextPainter _painter(String text, double size, Color color) => TextPainter(
        text: TextSpan(
          text: text,
          style: GoogleFonts.inter(
            fontSize: size,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

  @override
  bool shouldRepaint(AreaShapePainter old) =>
      old.corners != corners ||
      old.view.scale != view.scale ||
      old.view.size != view.size;
}
