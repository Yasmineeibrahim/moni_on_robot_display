enum ConnectStatus { editing, connected }

class ConnectState {
  static const int idLength = 5;

  final String robotId;
  final ConnectStatus status;

  const ConnectState({
    this.robotId = '',
    this.status = ConnectStatus.editing,
  });

  bool get canConnect => robotId.length == idLength;
}
