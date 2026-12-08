import 'package:flutter/material.dart';
import 'package:moni_on_robot_display/app_colors.dart';
import 'package:moni_on_robot_display/models/map_info.dart';

/// The area the user is drawing on the map: corners joined by lines, and
/// filled once there are three or more.
class AreaPolygonPainter extends CustomPainter {
  final MapInfo map;
  final List<Offset> corners;

  AreaPolygonPainter({required this.map, required this.corners});

  @override
  void paint(Canvas canvas, Size size) {
    if (corners.isEmpty) return;
    final double unit =
        map.width > map.height ? map.width / 100 : map.height / 100;
    final List<Offset> points = [
      for (final Offset c in corners) map.worldToPixel(c.dx, c.dy),
    ];

    final Path path = Path()..addPolygon(points, corners.length >= 3);
    if (corners.length >= 3) {
      canvas.drawPath(
        path,
        Paint()..color = AppColors.red.withValues(alpha: 0.25),
      );
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = AppColors.red
        ..style = PaintingStyle.stroke
        ..strokeWidth = unit * 0.5
        ..strokeJoin = StrokeJoin.round,
    );
    for (final Offset p in points) {
      canvas.drawCircle(p, unit, Paint()..color = AppColors.white);
      canvas.drawCircle(p, unit * 0.7, Paint()..color = AppColors.red);
    }
  }

  @override
  bool shouldRepaint(AreaPolygonPainter old) =>
      old.corners != corners || old.map != map;
}
