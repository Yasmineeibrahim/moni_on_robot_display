import 'dart:math';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:moni_on_robot_display/app_colors.dart';

// The barcode label on the robot, the light beam it projects, and the
// "Robot ID: #XXXX" bubble at the end of the beam.
//
// On first show: a laser scans the label, the beam grows out of it, the
// bubble pops in and the ID "decodes". After that it loops: the laser
// rescans, a pulse of light travels along the beam, the bubble flashes.
class RobotIdTag extends StatefulWidget {
  final String id;

  const RobotIdTag({super.key, this.id = 'XXXX'});

  static const double width = 360;
  static const double height = 170;

  @override
  State<RobotIdTag> createState() => _RobotIdTagState();
}

class _RobotIdTagState extends State<RobotIdTag> with TickerProviderStateMixin {
  // bubble position inside this widget's box
  static const Rect bubble = Rect.fromLTWH(123, 22, 215, 58);
  static const String decodeChars = '0123456789ABCDEFHKMNPRSTUVWXYZ';

  late final AnimationController intro = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  );
  late final AnimationController loop = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3200),
  );

  @override
  void initState() {
    super.initState();
    intro.addStatusListener((status) {
      if (status == AnimationStatus.completed) loop.repeat();
    });
    intro.forward();
  }

  @override
  void dispose() {
    intro.dispose();
    loop.dispose();
    super.dispose();
  }

  // 0 before [start], 1 after [end], eased in between
  double phase(double t, double start, double end,
      [Curve curve = Curves.easeInOut]) {
    return curve.transform(((t - start) / (end - start)).clamp(0.0, 1.0));
  }

  // smooth bump: 0 at [start] and [end], 1 in the middle
  double bump(double t, double start, double end) {
    if (t <= start || t >= end) return 0;
    return sin((t - start) / (end - start) * pi);
  }

  // one ID character: random while decoding, then the real one
  String idChar(int index, double t) {
    final double settleAt = 0.72 + 0.06 * index;
    if (t >= settleAt) return widget.id[index];
    final int frame = (t * 60).floor(); // changes ~33 times a second
    return decodeChars[Random(frame * 31 + index).nextInt(decodeChars.length)];
  }

  Widget buildBubble(double t, double flash) {
    final double appear = phase(t, 0.45, 0.7, Curves.easeOutBack);
    final TextStyle style = GoogleFonts.inter(
      fontSize: 20,
      fontWeight: FontWeight.w600,
      color: AppColors.black,
    );

    return Opacity(
      opacity: phase(t, 0.45, 0.6),
      child: Transform.scale(
        scale: 0.8 + 0.2 * appear,
        alignment: Alignment.bottomLeft,
        child: Container(
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: const Color(0xFFFFEDEC),
            border: Border.all(color: const Color(0xFFFD4B50), width: 2),
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: AppColors.red.withValues(alpha: 0.4 + 0.3 * flash),
                blurRadius: 14 + 8 * flash,
                spreadRadius: 1,
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Robot ID: #', style: style),
              // fixed-width slots so the text doesn't jiggle while decoding
              for (int i = 0; i < widget.id.length; i++)
                SizedBox(
                  width: 14,
                  child: Text(
                    idChar(i, t),
                    textAlign: TextAlign.center,
                    style: style,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // RepaintBoundary: only this tag is redrawn each frame
    return RepaintBoundary(
      child: SizedBox(
        width: RobotIdTag.width,
        height: RobotIdTag.height,
        child: AnimatedBuilder(
          animation: Listenable.merge([intro, loop]),
          builder: (context, child) {
            final double t = intro.value;
            final bool looping = intro.isCompleted;
            final double s = loop.value;

            // laser: once during the intro, then at the start of every loop
            final double? scan = !looping
                ? (t < 0.35 ? phase(t, 0, 0.35) : null)
                : (s < 0.4 ? phase(s, 0, 0.4) : null);
            // light pulse running along the beam, after each scan
            final double? pulse =
                looping && s > 0.3 && s < 0.85 ? phase(s, 0.3, 0.85) : null;
            // bubble flashes when the pulse reaches it
            final double flash = looping ? bump(s, 0.7, 1) : bump(t, 0.6, 1);

            return Stack(
              clipBehavior: Clip.none,
              children: [
                CustomPaint(
                  size: const Size(RobotIdTag.width, RobotIdTag.height),
                  painter: _TagPainter(
                    beam: phase(t, 0.2, 0.55),
                    labelGlow: phase(t, 0, 0.3) * (0.6 + 0.4 * (scan == null ? 0 : sin(scan * pi))),
                    scan: scan,
                    pulse: pulse,
                  ),
                ),
                Positioned.fromRect(rect: bubble, child: buildBubble(t, flash)),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _TagPainter extends CustomPainter {
  final double beam; // 0 = no beam, 1 = beam reaches the bubble
  final double labelGlow; // 0..1
  final double? scan; // laser position on the label 0 (top) .. 1 (bottom)
  final double? pulse; // light pulse position on the beam 0 (label) .. 1 (bubble)

  _TagPainter({
    required this.beam,
    required this.labelGlow,
    required this.scan,
    required this.pulse,
  });

  // label: a rounded card, slanted to sit on the robot's side
  static const Offset labelOrigin = Offset(15, 92);
  static const Size labelSize = Size(81, 57);
  static const double labelSlant = -0.111; // right side is 9px higher

  // beam corners: two on the label, two on the bubble
  static const Offset beamLabelTop = Offset(20, 91);
  static const Offset beamLabelBottom = Offset(95, 139);
  static const Offset beamBubbleTop = Offset(128, 30);
  static const Offset beamBubbleBottom = Offset(318, 79);

  // beam axis, used for the gradients
  static const Offset beamFrom = Offset(55, 116);
  static const Offset beamTo = Offset(230, 52);

  static const Color labelFill = Color(0xFFF5D4D4);
  static const Color labelBorder = Color(0xFFF0484E);
  static const Color labelInk = Color(0xFFDDA4A4);
  static const Color barInk = Color(0xFFC98A8A);

  // barcode: [x, width] of every bar, made once with a fixed seed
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

    // the far end grows from the label to the bubble
    final Offset farTop = Offset.lerp(beamLabelTop, beamBubbleTop, beam)!;
    final Offset farBottom =
        Offset.lerp(beamLabelBottom, beamBubbleBottom, beam)!;
    final Path path = Path()
      ..moveTo(beamLabelTop.dx, beamLabelTop.dy)
      ..lineTo(farTop.dx, farTop.dy)
      ..lineTo(farBottom.dx, farBottom.dy)
      ..lineTo(beamLabelBottom.dx, beamLabelBottom.dy)
      ..close();

    // pink light, strong at the label, fading toward the bubble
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

    // a brighter band travelling along the beam
    final double? p = pulse;
    if (p != null) {
      const double band = 0.14;
      final double fade = sin(p * pi); // soft start and end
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

    // red glow around the card
    canvas.drawRRect(
      card.inflate(1),
      Paint()
        ..color = AppColors.red.withValues(alpha: 0.4 + 0.35 * labelGlow)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 6 + 4 * labelGlow),
    );

    canvas.drawRRect(card, Paint()..color = labelFill);

    // three text lines + small square (logo)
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

    // barcode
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

    // laser scan line with a fading trail behind it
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

      // glowing line (may glow slightly outside the card)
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
  bool shouldRepaint(_TagPainter old) =>
      old.beam != beam ||
      old.labelGlow != labelGlow ||
      old.scan != scan ||
      old.pulse != pulse;
}
