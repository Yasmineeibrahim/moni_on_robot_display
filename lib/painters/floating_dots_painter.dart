import 'dart:math';

import 'package:flutter/material.dart';
import 'package:moni_on_robot_display/models/floating_dot.dart';

/// Red dots drifting slowly around the robot. They start from fixed random
/// spots (never on the robot itself) and move in small loops, fading in and
/// out. Every dot makes whole cycles per loop so the animation is seamless.
class FloatingDotsPainter extends CustomPainter {
  final double t;

  FloatingDotsPainter(this.t);

  static const int count = 110;
  static final List<FloatingDot> dots = _makeDots();

  static List<FloatingDot> _makeDots() {
    final Random rnd = Random(7);
    final List<FloatingDot> list = [];
    while (list.length < count) {
      // scatter over the area around the robot, a little more to the upper right
      final double x = 40 + rnd.nextDouble() * 760;
      final double y = 20 + rnd.nextDouble() * 700;
      // keep the robot body itself clear
      final bool onRobot = x > 235 && x < 590 && y > 190 && y < 650;
      if (onRobot) continue;
      list.add(FloatingDot(
        x: x,
        y: y,
        radius: 1.5 + rnd.nextDouble() * rnd.nextDouble() * 4,
        driftX: 6 + rnd.nextDouble() * 16,
        driftY: 6 + rnd.nextDouble() * 18,
        phase: rnd.nextDouble(),
        cycles: 1 + rnd.nextInt(2),
        alpha: 0.35 + rnd.nextDouble() * 0.6,
      ));
    }
    return list;
  }

  @override
  void paint(Canvas canvas, Size size) {
    const Color red = Color(0xFFE3141B);
    for (final FloatingDot d in dots) {
      final double a = 2 * pi * (t * d.cycles + d.phase);
      final double twinkle = 0.65 + 0.35 * sin(a * 2);
      canvas.drawCircle(
        Offset(d.x + d.driftX * sin(a), d.y + d.driftY * cos(a)),
        d.radius,
        Paint()..color = red.withValues(alpha: d.alpha * twinkle),
      );
    }
  }

  @override
  bool shouldRepaint(FloatingDotsPainter old) => old.t != t;
}
