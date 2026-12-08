import 'dart:math';

import 'package:flutter/material.dart';
import 'package:moni_on_robot_display/app_colors.dart';
import 'package:moni_on_robot_display/models/map_info.dart';

/// The robot on the live map: a small white square with a red view cone in
/// the direction it faces.
class RobotPosePainter extends CustomPainter {
  final MapInfo map;
  final Offset? pose;
  final double yaw;

  RobotPosePainter({required this.map, required this.pose, required this.yaw});

  @override
  void paint(Canvas canvas, Size size) {
    final Offset? world = pose;
    if (world == null) return;
    final double unit = max(map.width, map.height) / 100;
    final Offset center = map.worldToPixel(world.dx, world.dy);

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(-yaw); // the picture's y axis points down

    final Path cone = Path()
      ..moveTo(0, 0)
      ..arcTo(
        Rect.fromCircle(center: Offset.zero, radius: unit * 9),
        -0.45,
        0.9,
        false,
      )
      ..close();
    canvas.drawPath(
      cone,
      Paint()
        ..shader = RadialGradient(
          colors: [
            AppColors.red.withValues(alpha: 0.7),
            AppColors.red.withValues(alpha: 0),
          ],
        ).createShader(Rect.fromCircle(center: Offset.zero, radius: unit * 9)),
    );
    canvas.restore();

    final RRect body = RRect.fromRectAndRadius(
      Rect.fromCenter(center: center, width: unit * 2.6, height: unit * 2.6),
      Radius.circular(unit * 0.5),
    );
    canvas.drawRRect(body, Paint()..color = AppColors.white);
    canvas.drawRRect(
      body,
      Paint()
        ..color = AppColors.textDark
        ..style = PaintingStyle.stroke
        ..strokeWidth = unit * 0.3,
    );
    canvas.drawCircle(center, unit * 0.5, Paint()..color = AppColors.textDark);
  }

  @override
  bool shouldRepaint(RobotPosePainter old) =>
      old.pose != pose || old.yaw != yaw || old.map != map;
}
