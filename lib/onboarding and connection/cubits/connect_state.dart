enum ConnectStatus {
  editing,

  /// Looking for the robot on the Wi-Fi.
  searching,

  /// A robot with this ID answered on the Wi-Fi ([ConnectState.baseUrl]).
  found,

  /// Only robots with another ID answered.
  wrongId,

  /// No robot answered on this Wi-Fi: continue with Bluetooth.
  notFound,

  /// The user asked to set up the robot's Wi-Fi over Bluetooth.
  bluetooth,
}

class ConnectState {
  static const int idLength = 5;

  final String robotId;
  final ConnectStatus status;

  /// Address of the robot (when [status] is found).
  final String baseUrl;

  const ConnectState({
    this.robotId = '',
    this.status = ConnectStatus.editing,
    this.baseUrl = '',
  });

  bool get canConnect => robotId.length == idLength;
}
