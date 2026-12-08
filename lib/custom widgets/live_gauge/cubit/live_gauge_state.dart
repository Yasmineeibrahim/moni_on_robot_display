import 'dart:math';

/// One red tick of the gauge. Angles are in radians.
class GaugeTick {
  final double angle;
  final double radius;
  final double length;
  final double thickness;
  final double brightness;

  const GaugeTick({
    required this.angle,
    required this.radius,
    required this.length,
    required this.thickness,
    required this.brightness,
  });
}

class LiveGaugeState {
  static const double tickRadius = 318;
  static const double arcRadius = 308;
  static const int tickCount = 19;
  static const double firstAngle = 152;
  static const double lastAngle = 254;

  /// Tilt of the whole gauge, radians.
  final double sway;

  /// Brightness of the arc glow, 0.5..1.
  final double glow;
  final List<GaugeTick> ticks;

  const LiveGaugeState({
    required this.sway,
    required this.glow,
    required this.ticks,
  });

  static double _rad(double degrees) => degrees * pi / 180;

  /// A bright spot running along the ticks: 1 at its centre, 0 beyond 3 ticks.
  static double _scanLight(double distance) {
    if (distance.abs() >= 3) return 0;
    return 0.5 + 0.5 * cos(distance / 3 * pi);
  }

  factory LiveGaugeState.at(double progress) {
    final double wave = progress * 2 * pi;
    final double needle = lastAngle + 5 * sin(wave) + 1.5 * sin(wave * 3);
    final double scan = progress * (tickCount + 8) - 4;

    return LiveGaugeState(
      sway: _rad(1 * sin(wave)),
      glow: 0.75 + 0.25 * sin(wave * 2),
      ticks: [
        for (int i = 0; i < tickCount; i++)
          GaugeTick(
            angle: _rad(
                firstAngle + (lastAngle - firstAngle) * i / (tickCount - 1)),
            radius: tickRadius,
            length: i % 6 == 0 ? 40 : 28,
            thickness: i % 6 == 0 ? 13 : 10,
            brightness: 0.75 + 0.25 * _scanLight(i - scan),
          ),
        GaugeTick(
          angle: _rad(needle + 4.5),
          radius: tickRadius,
          length: 18,
          thickness: 8,
          brightness: 1,
        ),
        GaugeTick(
          angle: _rad(needle + 0.5),
          radius: arcRadius - 42,
          length: 22,
          thickness: 10,
          brightness: 1,
        ),
      ],
    );
  }
}
