import 'dart:math';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:moni_on_robot_display/models/area_viewport.dart';

/// The grid and the two rulers (left and bottom). Both rulers count the
/// distance from the robot, so each reads 0.00 at the robot and grows
/// outwards. The ticks follow the zoom.
class RulerGridPainter extends CustomPainter {
  static const List<double> _labelSteps = [
    0.05, 0.1, 0.2, 0.5, 1, 2, 5, 10, 20, 50, //
  ];

  final AreaViewport view;

  RulerGridPainter({required this.view});

  /// Metres between two numbered ticks at this zoom.
  static double labelStep(double scale) {
    for (final double step in _labelSteps) {
      if (step * scale >= 30) return step;
    }
    return _labelSteps.last;
  }

  /// Metres between two small ticks (a fraction of [labelStep]).
  static double minorStep(double scale, double labelStep) {
    for (final int parts in [5, 2]) {
      if (labelStep / parts * scale >= 6) return labelStep / parts;
    }
    return labelStep;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final double step = labelStep(view.scale);
    final double minor = minorStep(view.scale, step);
    final int every = (step / minor).round();

    _grid(canvas, size, step);

    final Paint line = Paint()
      ..color = Colors.black
      ..strokeWidth = 2.5;
    final Paint tick = Paint()
      ..color = Colors.black
      ..strokeWidth = 1.5;

    final double rx = view.verticalRulerX;
    final double ry = view.horizontalRulerY;
    final Offset o = view.origin;

    // vertical ruler: upwards and downwards from the robot's height
    canvas.drawLine(Offset(rx, 6), Offset(rx, ry), line);
    for (final int dir in [1, -1]) {
      for (int n = 0;; n++) {
        final double y = o.dy - dir * n * minor * view.scale;
        if (y < 6 || y > ry) break;
        final bool numbered = n % every == 0;
        canvas.drawLine(
          Offset(rx - (numbered ? 14 : 7), y),
          Offset(rx, y),
          tick,
        );
        if (numbered && !(n == 0 && dir == -1)) {
          _text(
            canvas,
            (n * minor).toStringAsFixed(2),
            Offset(rx - 18, y),
            anchor: const Offset(1, 0.5),
          );
        }
      }
    }

    // horizontal ruler: left and right of the robot
    canvas.drawLine(Offset(rx, ry), Offset(size.width - 6, ry), line);
    for (final int dir in [1, -1]) {
      for (int n = 0;; n++) {
        final double x = o.dx + dir * n * minor * view.scale;
        if (x < rx || x > size.width - 6) break;
        final bool numbered = n % every == 0;
        canvas.drawLine(
          Offset(x, ry),
          Offset(x, ry + (numbered ? 14 : 7)),
          tick,
        );
        if (numbered && !(n == 0 && dir == -1)) {
          _text(
            canvas,
            (n * minor).toStringAsFixed(2),
            Offset(x, ry + 18),
            anchor: const Offset(1, 0.5),
            rotate: true,
          );
        }
      }
    }
  }

  void _grid(Canvas canvas, Size size, double step) {
    final Paint paint = Paint()
      ..color = const Color(0xFFE6E3E3)
      ..strokeWidth = 1;
    final double ry = view.horizontalRulerY;
    final Offset o = view.origin;
    final double gap = step * view.scale;

    for (final int dir in [1, -1]) {
      for (int n = dir == 1 ? 0 : 1;; n++) {
        final double x = o.dx + dir * n * gap;
        if (x < view.verticalRulerX || x > size.width) break;
        canvas.drawLine(Offset(x, 0), Offset(x, ry), paint);
      }
      for (int n = dir == 1 ? 0 : 1;; n++) {
        final double y = o.dy - dir * n * gap;
        if (y < 0 || y > ry) break;
        canvas.drawLine(Offset(view.verticalRulerX, y), Offset(size.width, y),
            paint);
      }
    }
  }

  /// Draws [text] so that [anchor] (0..1 in each direction) of it sits on
  /// [at]. Rotated text reads bottom-to-top, like the ruler in the design.
  static void _text(
    Canvas canvas,
    String text,
    Offset at, {
    Offset anchor = Offset.zero,
    bool rotate = false,
  }) {
    final TextPainter painter = TextPainter(
      text: TextSpan(
        text: text,
        style: GoogleFonts.inter(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: Colors.black,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    canvas.save();
    canvas.translate(at.dx, at.dy);
    if (rotate) canvas.rotate(-pi / 2);
    final Size s = painter.size;
    painter.paint(canvas, Offset(-s.width * anchor.dx, -s.height * anchor.dy));
    canvas.restore();
  }

  @override
  bool shouldRepaint(RulerGridPainter old) =>
      old.view.scale != view.scale || old.view.size != view.size;
}
