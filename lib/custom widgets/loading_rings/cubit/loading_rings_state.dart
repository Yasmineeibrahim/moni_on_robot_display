import 'dart:math';

class LoadingRingsState {
  /// Full turns each ring makes in one 6 s loop (whole numbers keep the loop
  /// seamless), outer / middle / inner.
  static const List<int> turns = [1, 2, 3];
  static const List<double> diameters = [600, 460, 330];

  /// Where each ring's arcs start.
  static const List<double> phases = [0, pi / 3, 2 * pi / 3];

  /// All rings pulse together (every 2 s).
  final double scale;

  /// Current rotation of every ring, radians.
  final List<double> rotations;

  const LoadingRingsState({required this.scale, required this.rotations});

  factory LoadingRingsState.at(double t) {
    return LoadingRingsState(
      scale: 1 + 0.02 * sin(2 * pi * 3 * t),
      rotations: [
        for (int i = 0; i < diameters.length; i++)
          2 * pi * turns[i] * t + phases[i],
      ],
    );
  }
}
