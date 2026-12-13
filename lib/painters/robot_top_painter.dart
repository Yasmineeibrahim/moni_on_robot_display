import 'dart:math';

import 'package:flutter/material.dart';
import 'package:moni_on_robot_display/models/area_viewport.dart';

/// The robot seen from above, in the middle of the area editor. The front
/// (the screen side) points the way the robot faces.
class RobotTopPainter extends CustomPainter {
  /// Real size of the robot's footprint in metres.
  static const double _sizeMetres = 0.5;

  final AreaViewport view;

  /// Heading in radians (counter-clockwise from the right), or null to show
  /// the robot facing up.
  final double? yaw;

  RobotTopPainter({required this.view, required this.yaw});

  @override
  void paint(Canvas canvas, Size size) {
    final double side = (_sizeMetres * view.scale).clamp(26.0, 90.0);
    final Rect body = Rect.fromCenter(
      center: Offset.zero,
      width: side,
      height: side,
    );
    final RRect shell = RRect.fromRectAndRadius(body, Radius.circular(side * 0.2));

    canvas.save();
    canvas.translate(view.origin.dx, view.origin.dy);
    canvas.rotate(pi / 2 - (yaw ?? pi / 2));

    canvas.drawShadow(Path()..addRRect(shell), Colors.black, 6, true);
    canvas.drawRRect(shell, Paint()..color = const Color(0xFFF4F4F4));
    canvas.drawRRect(
      shell,
      Paint()
        ..color = const Color(0xFFD6D6D6)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );

    // screen on the front
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(0, -side * 0.18),
          width: side * 0.62,
          height: side * 0.26,
        ),
        Radius.circular(side * 0.05),
      ),
      Paint()..color = const Color(0xFF2B2B2B),
    );

    // yellow sensor strip at the front edge
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(0, -side * 0.5),
          width: side * 0.3,
          height: side * 0.06,
        ),
        Radius.circular(side * 0.03),
      ),
      Paint()..color = const Color(0xFFF2C200),
    );

    // lidar cap
    canvas.drawCircle(
      Offset(0, side * 0.14),
      side * 0.1,
      Paint()..color = const Color(0xFF3A3A3A),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(RobotTopPainter old) =>
      old.view.scale != view.scale ||
      old.view.size != view.size ||
      old.yaw != yaw;
}
