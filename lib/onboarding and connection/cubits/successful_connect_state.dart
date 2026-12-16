class SuccessfulConnectState {
  final double draw;

  final double signal;

  const SuccessfulConnectState({this.draw = 0, this.signal = 0});

  double get checkProgress => (draw * 3000 / 1600).clamp(0.0, 1.0);
}
