import 'dart:math';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:moni_on_robot_display/app_colors.dart';
import 'package:moni_on_robot_display/custom widgets/borderd_button.dart';
import 'package:moni_on_robot_display/custom widgets/design_canvas.dart';

/// Shown when the robot could not be reached. "Try Again" goes back to the
/// previous screen (the Wi-Fi details).
class ConnectFailed extends StatefulWidget {
  const ConnectFailed({super.key});

  @override
  State<ConnectFailed> createState() => _ConnectFailedState();
}

class _ConnectFailedState extends State<ConnectFailed>
    with SingleTickerProviderStateMixin {
  // slow loop that makes the dots drift and the robot bob
  late final AnimationController float = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 8),
  )..repeat();

  @override
  void dispose() {
    float.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F6F6),
      body: DesignCanvas(
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // sketch frame of the robot
            Positioned(
              left: 62,
              top: 88,
              width: 709,
              child: Image.asset('lib/assets/image 4.png'),
            ),
            // red dotted robot on top of the sketch
            Positioned(
              left: 48,
              top: 2,
              width: 735,
              child: AnimatedBuilder(
                animation: float,
                builder: (context, child) => Transform.translate(
                  offset: Offset(0, 5 * sin(2 * pi * float.value * 2)),
                  child: child,
                ),
                child: Image.asset('lib/assets/image 9.png'),
              ),
            ),
            // extra dots floating around the robot
            Positioned.fill(
              child: IgnorePointer(
                child: RepaintBoundary(
                  child: AnimatedBuilder(
                    animation: float,
                    builder: (context, _) => CustomPaint(
                      painter: _FloatingDotsPainter(float.value),
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              left: 119,
              top: 782,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Connection',
                    style: GoogleFonts.inter(
                      fontSize: 70,
                      fontWeight: FontWeight.w700,
                      height: 1.05,
                      letterSpacing: -1.5,
                      color: const Color(0xFFD90000),
                    ),
                  ),
                  Text(
                    'Unsuccessful',
                    style: GoogleFonts.inter(
                      fontSize: 70,
                      fontWeight: FontWeight.w700,
                      height: 1.05,
                      letterSpacing: -1.5,
                      color: AppColors.black,
                    ),
                  ),
                  const SizedBox(height: 33),
                  Text(
                    'The robot could not be connected. please check the \nrobot number, network, and try again.',
                    style: GoogleFonts.inter(
                      fontSize: 28,
                      fontWeight: FontWeight.w300,
                      height: 1.2,
                      color: const Color(0xFF555555),
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              left: 115,
              top: 1083,
              child: BorderedButton(
                text: 'Try Again',
                width: 378,
                icon: Image.asset('lib/assets/image 5.png', width: 28),
                onTap: () => Navigator.of(context).pop(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Red dots drifting slowly around the robot. They start from fixed random
/// spots (never on the robot itself) and move in small loops, fading in and
/// out. Every dot makes whole cycles per loop so the animation is seamless.
class _FloatingDotsPainter extends CustomPainter {
  final double t;

  _FloatingDotsPainter(this.t);

  static const int count = 110;
  static final List<_Dot> dots = _makeDots();

  static List<_Dot> _makeDots() {
    final Random rnd = Random(7);
    final List<_Dot> list = [];
    while (list.length < count) {
      // scatter over the area around the robot, a little more to the upper right
      final double x = 40 + rnd.nextDouble() * 760;
      final double y = 20 + rnd.nextDouble() * 700;
      // keep the robot body itself clear
      final bool onRobot = x > 235 && x < 590 && y > 190 && y < 650;
      if (onRobot) continue;
      list.add(_Dot(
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
    for (final _Dot d in dots) {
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
  bool shouldRepaint(_FloatingDotsPainter old) => old.t != t;
}

class _Dot {
  final double x, y, radius, driftX, driftY, phase, alpha;
  final int cycles;

  const _Dot({
    required this.x,
    required this.y,
    required this.radius,
    required this.driftX,
    required this.driftY,
    required this.phase,
    required this.cycles,
    required this.alpha,
  });
}
