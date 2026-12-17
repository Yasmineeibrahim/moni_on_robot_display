import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:moni_on_robot_display/models/floor_plan.dart';

class _Block {
  final List<Offset> base;
  final double height;
  final Color top;
  final Color left;
  final Color right;

  _Block(this.base, this.height, this.top, this.left, this.right);

  double get depth =>
      base.fold(0.0, (sum, p) => sum + p.dx + p.dy) / base.length;
}

class PlanIsoPainter extends CustomPainter {
  static const double _cos = 0.866;
  static const double _sin = 0.5;
  static const double _wallHeight = 0.9;
  static const double _wallThickness = 0.12;
  static const double _furnitureHeight = 0.7;

  final FloorPlan plan;

  const PlanIsoPainter(this.plan);

  @override
  void paint(Canvas canvas, Size size) {
    final Rect b = plan.bounds;
    Offset local(Offset p) => Offset(p.dx - b.left, b.bottom - p.dy);

    final double w = b.width;
    final double d = b.height;
    final double minX = -d * _cos;
    final double maxX = w * _cos;
    final double minY = -_wallHeight;
    final double maxY = (w + d) * _sin;
    final double unit = math.min(
      (size.width - 40) / (maxX - minX),
      (size.height - 40) / (maxY - minY),
    );
    final Offset origin = Offset(
      (size.width - (maxX - minX) * unit) / 2 - minX * unit,
      (size.height - (maxY - minY) * unit) / 2 - minY * unit,
    );

    Offset project(Offset p, double z) => Offset(
          origin.dx + (p.dx - p.dy) * _cos * unit,
          origin.dy + ((p.dx + p.dy) * _sin - z) * unit,
        );

    final Paint fill = Paint();
    void polygon(List<Offset> points, Color color) {
      final Path path = Path()..addPolygon(points, true);
      canvas.drawPath(path, fill..color = color);
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.8
          ..color = color,
      );
    }

    if (plan.outline.length >= 3) {
      polygon(
        [for (final Offset p in plan.outline) project(local(p), 0)],
        const Color(0xFFE9ECF2),
      );
    }

    final List<_Block> blocks = [];
    for (final PlanWall wall in plan.walls) {
      final Offset a = local(wall.a);
      final Offset c = local(wall.b);
      final Offset dir = c - a;
      if (dir.distance < 0.01) continue;
      final Offset n = Offset(-dir.dy, dir.dx) / dir.distance * (_wallThickness / 2);
      blocks.add(_Block(
        [a + n, c + n, c - n, a - n],
        _wallHeight,
        const Color(0xFF4A5668),
        const Color(0xFF2B3544),
        const Color(0xFF1B222D),
      ));
    }
    for (final List<Offset> poly in plan.furniture) {
      blocks.add(_Block(
        [for (final Offset p in poly) local(p)],
        _furnitureHeight,
        const Color(0xFFE6D5B3),
        const Color(0xFFC9B58F),
        const Color(0xFFB09E7B),
      ));
    }
    blocks.sort((x, y) => x.depth.compareTo(y.depth));

    for (final _Block block in blocks) {
      final List<Offset> base = block.base;
      final List<int> order = List.generate(base.length, (i) => i)
        ..sort((i, j) {
          Offset mid(int k) => (base[k] + base[(k + 1) % base.length]) / 2;
          final Offset mi = mid(i);
          final Offset mj = mid(j);
          return (mi.dx + mi.dy).compareTo(mj.dx + mj.dy);
        });
      for (final int i in order) {
        final Offset p = base[i];
        final Offset q = base[(i + 1) % base.length];
        final Offset edge = q - p;
        final Color color =
            edge.dx.abs() >= edge.dy.abs() ? block.left : block.right;
        polygon(
          [
            project(p, 0),
            project(q, 0),
            project(q, block.height),
            project(p, block.height),
          ],
          color,
        );
      }
      polygon([for (final Offset p in base) project(p, block.height)], block.top);
    }
  }

  @override
  bool shouldRepaint(PlanIsoPainter old) => old.plan != plan;
}
