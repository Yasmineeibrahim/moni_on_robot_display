class SettingsState {
  final String ip;

  final int? port;

  const SettingsState({this.ip = '', this.port});

  bool get hasRobot => ip.isNotEmpty && port != null;
}
