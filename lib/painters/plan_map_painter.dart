import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:moni_on_robot_display/app_colors.dart';
import 'package:moni_on_robot_display/models/floor_plan.dart';

class PlanMapPainter extends CustomPainter {
  final FloorPlan plan;
  final bool showDimensions;

  const PlanMapPainter(this.plan, {required this.showDimensions});

  @override
  void paint(Canvas canvas, Size size) {
    const double margin = 70;
    final Rect b = plan.bounds;
    final double k = math.min(
      (size.width - margin * 2) / math.max(b.width, 0.1),
      (size.height - margin * 2) / math.max(b.height, 0.1),
    );
    final Offset centre = size.center(Offset.zero);
    Offset map(Offset p) => Offset(
          centre.dx + (p.dx - b.center.dx) * k,
          centre.dy - (p.dy - b.center.dy) * k,
        );

    if (plan.outline.length >= 3) {
      final Path floor = Path()
        ..addPolygon([for (final Offset p in plan.outline) map(p)], true);
      canvas.drawPath(floor, Paint()..color = const Color(0xFFECEFF4));
    }

    for (final List<Offset> poly in plan.furniture) {
      canvas.drawPath(
        Path()..addPolygon([for (final Offset p in poly) map(p)], true),
        Paint()..color = const Color(0xFFD9C7A5),
      );
    }

    final Paint wall = Paint()
      ..color = const Color(0xFF1F2937)
      ..strokeWidth = 9
      ..strokeCap = StrokeCap.round;
    for (final PlanWall w in plan.walls) {
      canvas.drawLine(map(w.a), map(w.b), wall);
    }

    final Paint opening = Paint()
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.butt;
    for (final PlanOpening o in plan.openings) {
      opening.color = o.door ? const Color(0xFF2E9E5B) : const Color(0xFF9AA3AF);
      final Offset a = map(o.a);
      final Offset c = map(o.b);
      final double len = (c - a).distance;
      if (len < 1) continue;
      final Offset step = (c - a) / len;
      for (double t = 0; t < len; t += 14) {
        canvas.drawLine(a + step * t, a + step * math.min(t + 8, len), opening);
      }
    }

    if (!showDimensions) return;

    final Rect box = Rect.fromPoints(map(Offset(b.left, b.top)), map(Offset(b.right, b.bottom)));
    final Paint line = Paint()
      ..color = AppColors.red
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;

    final double topY = box.top - 26;
    canvas.drawLine(Offset(box.left, topY), Offset(box.right, topY), line);
    for (final double x in [box.left, box.right]) {
      canvas.drawLine(Offset(x, topY - 8), Offset(x, topY + 8), line);
    }
    _label(canvas, '${b.width.toStringAsFixed(2)} m',
        Offset(box.center.dx, topY), AppColors.red, AppColors.white, 20);

    final double leftX = box.left - 26;
    canvas.drawLine(Offset(leftX, box.top), Offset(leftX, box.bottom), line);
    for (final double y in [box.top, box.bottom]) {
      canvas.drawLine(Offset(leftX - 8, y), Offset(leftX + 8, y), line);
    }
    _label(canvas, '${b.height.toStringAsFixed(2)} m',
        Offset(leftX, box.center.dy), AppColors.red, AppColors.white, 20);

    for (final PlanWall w in plan.walls) {
      if (w.length < 0.8) continue;
      _label(
        canvas,
        '${w.length.toStringAsFixed(2)} m',
        (map(w.a) + map(w.b)) / 2,
        AppColors.white,
        AppColors.textDark,
        15,
      );
    }
  }

  void _label(Canvas canvas, String text, Offset at, Color background,
      Color foreground, double fontSize) {
    final TextPainter painter = TextPainter(
      text: TextSpan(
        text: text,
        style: GoogleFonts.inter(
          fontSize: fontSize,
          fontWeight: FontWeight.w700,
          color: foreground,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final RRect pill = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: at,
        width: painter.width + fontSize,
        height: painter.height + fontSize * 0.5,
      ),
      const Radius.circular(20),
    );
    canvas.drawRRect(pill, Paint()..color = background);
    if (background == AppColors.white) {
      canvas.drawRRect(
        pill,
        Paint()
          ..style = PaintingStyle.stroke
          ..color = const Color(0xFFD0D4DB),
      );
    }
    painter.paint(canvas, at - Offset(painter.width / 2, painter.height / 2));
  }

  @override
  bool shouldRepaint(PlanMapPainter old) =>
      old.plan != plan || old.showDimensions != showDimensions;
}
