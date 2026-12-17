import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:moni_on_robot_display/models/scan_output.dart';

class IsoModelPainter extends CustomPainter {
  static const double _cos = 0.866;
  static const double _sin = 0.5;
  static const double _wallHeight = 1.7;
  static const int _maxCells = 80;

  final ScanOutput output;

  const IsoModelPainter(this.output);

  @override
  void paint(Canvas canvas, Size size) {
    final int f = (math.max(output.cols, output.rows) / _maxCells).ceil();
    final int gc = (output.cols / f).ceil();
    final int gr = (output.rows / f).ceil();
    final Uint8List grid = Uint8List(gc * gr);
    final int wallNeeded = math.max(1, (f * f * 0.2).ceil());

    for (int gy = 0; gy < gr; gy++) {
      for (int gx = 0; gx < gc; gx++) {
        int walls = 0;
        int known = 0;
        for (int y = gy * f; y < math.min(output.rows, gy * f + f); y++) {
          for (int x = gx * f; x < math.min(output.cols, gx * f + f); x++) {
            final int kind = output.cells[y * output.cols + x];
            if (kind == 2) walls++;
            if (kind != 0) known++;
          }
        }
        grid[gy * gc + gx] = walls >= wallNeeded ? 2 : (known > 0 ? 1 : 0);
      }
    }

    final double minX = -gr * _cos;
    final double maxX = gc * _cos;
    final double minY = -_wallHeight;
    final double maxY = (gc + gr) * _sin;
    final double unit = math.min(
      size.width / (maxX - minX),
      size.height / (maxY - minY),
    );
    final Offset origin = Offset(
      (size.width - (maxX - minX) * unit) / 2 - minX * unit,
      (size.height - (maxY - minY) * unit) / 2 - minY * unit,
    );

    Offset project(double x, double y, double z) => Offset(
          origin.dx + (x - y) * _cos * unit,
          origin.dy + ((x + y) * _sin - z) * unit,
        );

    Path quad(Offset a, Offset b, Offset c, Offset d) => Path()
      ..moveTo(a.dx, a.dy)
      ..lineTo(b.dx, b.dy)
      ..lineTo(c.dx, c.dy)
      ..lineTo(d.dx, d.dy)
      ..close();

    final Paint fill = Paint()..style = PaintingStyle.fill;
    final Paint seam = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;

    void face(Path path, Color color) {
      canvas.drawPath(path, fill..color = color);
      canvas.drawPath(path, seam..color = color);
    }

    for (int y = 0; y < gr; y++) {
      for (int x = 0; x < gc; x++) {
        if (grid[y * gc + x] == 0) continue;
        face(
          quad(
            project(x.toDouble(), y.toDouble(), 0),
            project(x + 1.0, y.toDouble(), 0),
            project(x + 1.0, y + 1.0, 0),
            project(x.toDouble(), y + 1.0, 0),
          ),
          const Color(0xFFE9ECF2),
        );
      }
    }

    for (int y = 0; y < gr; y++) {
      for (int x = 0; x < gc; x++) {
        if (grid[y * gc + x] != 2) continue;
        final double fx = x.toDouble();
        final double fy = y.toDouble();
        face(
          quad(
            project(fx, fy + 1, 0),
            project(fx + 1, fy + 1, 0),
            project(fx + 1, fy + 1, _wallHeight),
            project(fx, fy + 1, _wallHeight),
          ),
          const Color(0xFF2B3544),
        );
        face(
          quad(
            project(fx + 1, fy, 0),
            project(fx + 1, fy + 1, 0),
            project(fx + 1, fy + 1, _wallHeight),
            project(fx + 1, fy, _wallHeight),
          ),
          const Color(0xFF1B222D),
        );
        face(
          quad(
            project(fx, fy, _wallHeight),
            project(fx + 1, fy, _wallHeight),
            project(fx + 1, fy + 1, _wallHeight),
            project(fx, fy + 1, _wallHeight),
          ),
          const Color(0xFF4A5668),
        );
      }
    }
  }

  @override
  bool shouldRepaint(IsoModelPainter old) => old.output != output;
}
