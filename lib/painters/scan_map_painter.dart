import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:moni_on_robot_display/app_colors.dart';
import 'package:moni_on_robot_display/models/scan_output.dart';

class ScanMapPainter extends CustomPainter {
  final ScanOutput output;
  final bool showDimensions;

  const ScanMapPainter(this.output, {required this.showDimensions});

  @override
  void paint(Canvas canvas, Size size) {
    const double margin = 56;
    final double iw = output.smooth.width.toDouble();
    final double ih = output.smooth.height.toDouble();
    final double scale = math.min(
      (size.width - margin * 2) / iw,
      (size.height - margin * 2) / ih,
    );
    final Rect dst = Rect.fromCenter(
      center: size.center(Offset.zero),
      width: iw * scale,
      height: ih * scale,
    );

    canvas.drawImageRect(
      output.smooth,
      Rect.fromLTWH(0, 0, iw, ih),
      dst,
      Paint()..filterQuality = FilterQuality.high,
    );

    if (!showDimensions) return;

    final double k = scale * ScanOutput.smoothScale;
    final Rect free = Rect.fromLTRB(
      dst.left + output.freeBounds.left * k,
      dst.top + output.freeBounds.top * k,
      dst.left + output.freeBounds.right * k,
      dst.top + output.freeBounds.bottom * k,
    );

    final Paint line = Paint()
      ..color = AppColors.red
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;

    final double topY = free.top - 22;
    canvas.drawLine(Offset(free.left, topY), Offset(free.right, topY), line);
    for (final double x in [free.left, free.right]) {
      canvas.drawLine(Offset(x, topY - 8), Offset(x, topY + 8), line);
    }
    _label(canvas, '${output.widthM.toStringAsFixed(2)} m',
        Offset(free.center.dx, topY));

    final double leftX = free.left - 22;
    canvas.drawLine(Offset(leftX, free.top), Offset(leftX, free.bottom), line);
    for (final double y in [free.top, free.bottom]) {
      canvas.drawLine(Offset(leftX - 8, y), Offset(leftX + 8, y), line);
    }
    _label(canvas, '${output.depthM.toStringAsFixed(2)} m',
        Offset(leftX, free.center.dy));
  }

  void _label(Canvas canvas, String text, Offset center) {
    final TextPainter painter = TextPainter(
      text: TextSpan(
        text: text,
        style: GoogleFonts.inter(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: AppColors.white,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final RRect pill = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: center,
        width: painter.width + 22,
        height: painter.height + 10,
      ),
      const Radius.circular(20),
    );
    canvas.drawRRect(pill, Paint()..color = AppColors.red);
    painter.paint(
      canvas,
      center - Offset(painter.width / 2, painter.height / 2),
    );
  }

  @override
  bool shouldRepaint(ScanMapPainter old) =>
      old.output != output || old.showDimensions != showDimensions;
}
