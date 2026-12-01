sealed class LoadingEvent {
  const LoadingEvent();
}

/// The loading screen opened: set up the robot's Wi-Fi over Bluetooth.
class LoadingStarted extends LoadingEvent {
  final String robotId;
  final String ssid;
  final String password;

  const LoadingStarted({
    required this.robotId,
    required this.ssid,
    required this.password,
  });
}
