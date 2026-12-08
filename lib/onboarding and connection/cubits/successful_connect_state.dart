class SuccessfulConnectState {
  /// Check-mark animation (circle, then tick, hold), 0..1 over 3 s.
  final double draw;

  /// Signal rings sent out from the lidar, 0..1 over 4 s.
  final double signal;

  const SuccessfulConnectState({this.draw = 0, this.signal = 0});

  /// The painter finishes the check in the first 1.6 s of the 3 s loop and
  /// then holds it.
  double get checkProgress => (draw * 3000 / 1600).clamp(0.0, 1.0);
}
