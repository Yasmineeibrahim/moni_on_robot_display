import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:moni_on_robot_display/app_colors.dart';
import 'package:moni_on_robot_display/custom widgets/design_canvas.dart';
import 'package:moni_on_robot_display/custom widgets/red_button.dart';
import 'package:moni_on_robot_display/scanning/screens/scanning_confirmation.dart';

/// Shown once the robot has joined the Wi-Fi and is reachable.
class SuccessfulConnect extends StatefulWidget {
  final String baseUrl;

  const SuccessfulConnect({super.key, required this.baseUrl});

  @override
  State<SuccessfulConnect> createState() => _SuccessfulConnectState();
}

class _SuccessfulConnectState extends State<SuccessfulConnect>
    with TickerProviderStateMixin {
  // draws the circle, then writes the tick, holds, and loops
  late final AnimationController draw = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3000),
  )..repeat();

  // drives the signal rings sent out from the lidar
  late final AnimationController signal = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 4),
  )..repeat();

  @override
  void dispose() {
    signal.dispose();
    draw.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // soft red glow, top left
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: Alignment(-1, -0.8),
                radius: 0.9,
                colors: [Color(0x33E3141B), Color(0x00E3141B)],
              ),
            ),
          ),
          // warm fade behind the text, full screen width
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: MediaQuery.sizeOf(context).height * 0.565,
            child: Image.asset('lib/assets/Rectangle 4.png', fit: BoxFit.fill),
          ),
          DesignCanvas(
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                // robot top
                Positioned(
                  left: 97,
                  top: 259,
                  width: 780,
                  child: Image.asset('lib/assets/image 1.png'),
                ),
                // live signal rings sent out from the lidar
                Positioned(
                  left: 0,
                  top: 0,
                  width: 834,
                  height: 560,
                  child: IgnorePointer(
                    child: RepaintBoundary(
                      child: AnimatedBuilder(
                        animation: signal,
                        builder: (context, _) => CustomPaint(
                          painter: _SignalRingsPainter(signal.value),
                        ),
                      ),
                    ),
                  ),
                ),
                // title
                Positioned(
                  left: 0,
                  right: 0,
                  top: 872,
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(right: 16, top: 6),
                            child: AnimatedBuilder(
                              animation: draw,
                              builder: (context, _) => CustomPaint(
                                size: const Size.square(56),
                                painter: _CheckPainter(
                                    (draw.value * 3000 / 1600).clamp(0.0, 1.0)),
                              ),
                            ),
                          ),
                          Text(
                            'Successful',
                            style: GoogleFonts.inter(
                              fontSize: 65,
                              fontWeight: FontWeight.w600,
                              height: 1,
                              letterSpacing: -2,
                              color: const Color(0xFFD90000),
                            ),
                          ),
                        ],
                      ),
                      Text(
                        'CONNECTION',
                        style: GoogleFonts.inter(
                          fontSize: 65,
                          fontWeight: FontWeight.w700,
                          height: 1,
                          letterSpacing: -2,
                          color: AppColors.black,
                        ),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  left: 110,
                  right: 110,
                  top: 1018,
                  child: Text(
                    'The robot is connected successfully and ready to operate!',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(
                      fontSize: 24,
                      fontWeight: FontWeight.w300,
                      height: 1.2,
                      color: AppColors.textDark,
                    ),
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 20,
                  child: Center(
                    child: RedButton(
                      text: 'Lets Get Started!',
                      width: 378,
                      onTap: () => Navigator.of(context).pushReplacement(
                        MaterialPageRoute(
                          builder: (context) =>
                              ScanningConfirmation(baseUrl: widget.baseUrl),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A red circle that draws itself (first 55% of [t]), then a tick that is
/// written inside it.
class _CheckPainter extends CustomPainter {
  final double t;

  _CheckPainter(this.t);

  @override
  void paint(Canvas canvas, Size size) {
    final double circleT = Curves.easeInOut.transform((t / 0.55).clamp(0, 1));
    final double tickT =
        Curves.easeOut.transform(((t - 0.6) / 0.4).clamp(0, 1));

    final Rect rect = Offset.zero & size;
    final Path circle = Path()..addArc(rect.deflate(2), -1.5708, 6.28318);

    // soft fill + glow fade in with the circle
    canvas.drawCircle(
      rect.center,
      size.width / 2 - 2,
      Paint()
        ..color = const Color(0xFFE3141B).withValues(alpha: 0.25 * circleT),
    );
    canvas.drawCircle(
      rect.center,
      size.width / 2,
      Paint()
        ..color = const Color(0xFFE3141B).withValues(alpha: 0.3 * circleT)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );

    final Paint ring = Paint()
      ..color = const Color(0xFFE3141B)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    for (final m in circle.computeMetrics()) {
      canvas.drawPath(m.extractPath(0, m.length * circleT), ring);
    }

    final Path tick = Path()
      ..moveTo(size.width * 0.28, size.height * 0.52)
      ..lineTo(size.width * 0.44, size.height * 0.68)
      ..lineTo(size.width * 0.73, size.height * 0.35);
    final Paint tickPaint = Paint()
      ..color = const Color(0xFFE3141B)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    for (final m in tick.computeMetrics()) {
      canvas.drawPath(m.extractPath(0, m.length * tickT), tickPaint);
    }
  }

  @override
  bool shouldRepaint(_CheckPainter old) => old.t != t;
}

/// Flat glass rings that grow out of the lidar one after another, fading in
/// at the start and out as they reach the edge. Their bottoms stay near the
/// lidar so they look like they sit on the same 3D plane.
class _SignalRingsPainter extends CustomPainter {
  final double t;

  _SignalRingsPainter(this.t);

  static const int count = 4;
  static const double centerX = 545;
  static const double bottomY = 500; // lidar top, where the rings start
  static const double minWidth = 300;
  static const double maxWidth = 900;
  static const double flatten = 0.47; // height / width (perspective)

  @override
  void paint(Canvas canvas, Size size) {
    const Color red = Color(0xFFE3141B);

    for (int i = 0; i < count; i++) {
      final double p = (t + i / count) % 1;
      final double grow = Curves.easeOut.transform(p);
      final double w = minWidth + (maxWidth - minWidth) * grow;
      final double h = w * flatten;
      // quick fade in, long fade out
      final double alpha =
          (p < 0.12 ? p / 0.12 : 1 - (p - 0.12) / 0.88).clamp(0.0, 1.0);

      final Rect r = Rect.fromLTWH(centerX - w / 2, bottomY - h, w, h);

      // thickness of the glass slab, a bit more for bigger (closer) rings
      final double depth = 10 + 10 * grow;
      final Rect low = r.shift(Offset(0, depth));

      // soft shadow cast on the floor under the ring
      canvas.drawOval(
        low.shift(Offset(0, depth * 0.8)),
        Paint()
          ..color = const Color(0xFF3A0508).withValues(alpha: 0.10 * alpha)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14),
      );

      // side wall: the lower rim joined to the upper rim
      // only the crescent visible below the top face (no overlap with it)
      final Path slab = Path.combine(
        PathOperation.union,
        Path.combine(
          PathOperation.union,
          Path()..addOval(r),
          Path()..addOval(low),
        ),
        Path()
          ..addRect(
            Rect.fromLTRB(r.left, r.center.dy, r.right, low.center.dy),
          ),
      );
      final Path side =
          Path.combine(PathOperation.difference, slab, Path()..addOval(r));
      canvas.drawPath(
        side,
        Paint()
          ..shader = LinearGradient(
            colors: [
              const Color(0xFFB30F15).withValues(alpha: 0.55 * alpha),
              red.withValues(alpha: 0.30 * alpha),
              const Color(0xFFB30F15).withValues(alpha: 0.55 * alpha),
            ],
          ).createShader(low),
      );
      // lower rim line
      canvas.drawOval(
        low,
        Paint()
          ..color = red.withValues(alpha: 0.55 * alpha)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );

      // glassy pink top face, stronger towards the rim
      canvas.drawOval(
        r,
        Paint()
          ..shader = RadialGradient(
            colors: [
              Colors.white.withValues(alpha: 0.35 * alpha),
              red.withValues(alpha: 0.06 * alpha),
              red.withValues(alpha: 0.26 * alpha),
            ],
            stops: const [0, 0.55, 1],
          ).createShader(r),
      );
      // blurred glow
      canvas.drawOval(
        r,
        Paint()
          ..color = red.withValues(alpha: 0.35 * alpha)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 8
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
      );
      // thin crisp rim
      canvas.drawOval(
        r,
        Paint()
          ..color = red.withValues(alpha: 0.9 * alpha)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
      // white highlight on the upper-left of the rim
      canvas.drawArc(
        r.deflate(3),
        3.14159 * 0.95,
        3.14159 * 0.6,
        false,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.85 * alpha)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(_SignalRingsPainter old) => old.t != t;
}
