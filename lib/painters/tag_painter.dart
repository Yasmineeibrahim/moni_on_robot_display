import 'dart:math';

import 'package:flutter/material.dart';
import 'package:moni_on_robot_display/app_colors.dart';

class TagPainter extends CustomPainter {
  final double beam;
  final double labelGlow;
  final double? scan;
  final double? pulse;

  TagPainter({
    required this.beam,
    required this.labelGlow,
    required this.scan,
    required this.pulse,
  });

  static const Offset labelOrigin = Offset(15, 92);
  static const Size labelSize = Size(81, 57);
  static const double labelSlant = -0.111;

  static const Offset beamLabelTop = Offset(20, 91);
  static const Offset beamLabelBottom = Offset(95, 139);
  static const Offset beamBubbleTop = Offset(128, 30);
  static const Offset beamBubbleBottom = Offset(318, 79);

  static const Offset beamFrom = Offset(55, 116);
  static const Offset beamTo = Offset(230, 52);

  static const Color labelFill = Color(0xFFF5D4D4);
  static const Color labelBorder = Color(0xFFF0484E);
  static const Color labelInk = Color(0xFFDDA4A4);
  static const Color barInk = Color(0xFFC98A8A);

  static final List<List<double>> bars = () {
    final Random random = Random(7);
    final List<List<double>> result = [];
    double x = 0;
    while (x < 64) {
      final double width = [1.0, 1.0, 1.5, 2.0, 2.5][random.nextInt(5)];
      result.add([x, width]);
      x += width + [1.0, 1.5, 2.0][random.nextInt(3)];
    }
    return result;
  }();

  @override
  void paint(Canvas canvas, Size size) {
    paintBeam(canvas);
    paintLabel(canvas);
  }

  void paintBeam(Canvas canvas) {
    if (beam <= 0) return;

    final Offset farTop = Offset.lerp(beamLabelTop, beamBubbleTop, beam)!;
    final Offset farBottom =
        Offset.lerp(beamLabelBottom, beamBubbleBottom, beam)!;
    final Path path = Path()
      ..moveTo(beamLabelTop.dx, beamLabelTop.dy)
      ..lineTo(farTop.dx, farTop.dy)
      ..lineTo(farBottom.dx, farBottom.dy)
      ..lineTo(beamLabelBottom.dx, beamLabelBottom.dy)
      ..close();

    canvas.drawPath(
      path,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.bottomLeft,
          end: Alignment.topRight,
          colors: [
            AppColors.red.withValues(alpha: 0.38),
            AppColors.red.withValues(alpha: 0.10),
          ],
        ).createShader(Rect.fromPoints(beamFrom, beamTo))
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.5),
    );

    final double? p = pulse;
    if (p != null) {
      const double band = 0.14;
      final double fade = sin(p * pi);
      canvas.drawPath(
        path,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.bottomLeft,
            end: Alignment.topRight,
            colors: [
              AppColors.red.withValues(alpha: 0),
              AppColors.red.withValues(alpha: 0.45 * fade),
              AppColors.red.withValues(alpha: 0),
            ],
            stops: [
              (p - band).clamp(0.0, 1.0),
              p.clamp(0.0, 1.0),
              (p + band).clamp(0.0, 1.0),
            ],
          ).createShader(Rect.fromPoints(beamFrom, beamTo))
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2),
      );
    }
  }

  void paintLabel(Canvas canvas) {
    canvas.save();
    canvas.translate(labelOrigin.dx, labelOrigin.dy);
    canvas.transform((Matrix4.identity()..setEntry(1, 0, labelSlant)).storage);

    final RRect card = RRect.fromRectAndRadius(
      Offset.zero & labelSize,
      const Radius.circular(4),
    );

    canvas.drawRRect(
      card.inflate(1),
      Paint()
        ..color = AppColors.red.withValues(alpha: 0.4 + 0.35 * labelGlow)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 6 + 4 * labelGlow),
    );

    canvas.drawRRect(card, Paint()..color = labelFill);

    final Paint ink = Paint()
      ..color = labelInk
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(9, 9), const Offset(45, 9), ink);
    canvas.drawLine(const Offset(9, 16), const Offset(40, 16), ink);
    canvas.drawLine(const Offset(9, 23), const Offset(35, 23), ink);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(58, 6, 14, 14),
        const Radius.circular(1.5),
      ),
      Paint()..color = labelInk,
    );

    final Paint barPaint = Paint()..color = barInk;
    for (final List<double> bar in bars) {
      canvas.drawRect(Rect.fromLTWH(9 + bar[0], 31, bar[1], 19), barPaint);
    }

    canvas.drawRRect(
      card,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = labelBorder,
    );

    final double? scanPos = scan;
    if (scanPos != null) {
      final double y = 2 + (labelSize.height - 4) * scanPos;
      final double opacity = sin(scanPos * pi).clamp(0.0, 1.0);
      canvas.save();
      canvas.clipRRect(card);
      canvas.drawRect(
        Rect.fromLTRB(0, y - 12, labelSize.width, y),
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.red.withValues(alpha: 0),
              AppColors.red.withValues(alpha: 0.28 * opacity),
            ],
          ).createShader(Rect.fromLTRB(0, y - 12, labelSize.width, y)),
      );
      canvas.restore();

      canvas.drawLine(
        Offset(-3, y),
        Offset(labelSize.width + 3, y),
        Paint()
          ..color = AppColors.red.withValues(alpha: 0.7 * opacity)
          ..strokeWidth = 5
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
      );
      canvas.drawLine(
        Offset(-1, y),
        Offset(labelSize.width + 1, y),
        Paint()
          ..color = AppColors.white.withValues(alpha: 0.9 * opacity)
          ..strokeWidth = 1.2
          ..strokeCap = StrokeCap.round,
      );
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(TagPainter old) =>
      old.beam != beam ||
      old.labelGlow != labelGlow ||
      old.scan != scan ||
      old.pulse != pulse;
}
