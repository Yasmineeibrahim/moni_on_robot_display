class RobotStatusState {
  final bool connected;
  final double? volts;
  final int? wheels;

  const RobotStatusState({this.connected = false, this.volts, this.wheels});

  static const double _emptyVolts = 9.9;
  static const double _fullVolts = 12.6;
  static const double _lowVolts = 11.1;

  int? get battery {
    final double? value = volts;
    if (value == null) return null;
    final double share = (value - _emptyVolts) / (_fullVolts - _emptyVolts);
    return (share * 100).round().clamp(0, 100);
  }

  bool get batteryLow => (volts ?? _fullVolts) < _lowVolts;

  bool get wheelsBad => (wheels ?? 100) < 100;
}
