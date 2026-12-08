class SettingsState {
  /// The robot's IP address, or '' when no robot has been connected yet.
  final String ip;

  /// The robot's port, or null when no robot has been connected yet.
  final int? port;

  const SettingsState({this.ip = '', this.port});

  bool get hasRobot => ip.isNotEmpty && port != null;
}
