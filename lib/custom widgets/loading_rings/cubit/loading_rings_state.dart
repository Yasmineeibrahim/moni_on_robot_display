import 'dart:math';

class LoadingRingsState {
  static const List<int> turns = [1, 2, 3];
  static const List<double> diameters = [600, 460, 330];

  static const List<double> phases = [0, pi / 3, 2 * pi / 3];

  final double scale;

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
