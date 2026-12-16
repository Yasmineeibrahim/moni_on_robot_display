enum ConnectStatus {
  editing,

  searching,

  found,

  wrongId,

  notFound,

  bluetooth,
}

class ConnectState {
  static const int idLength = 5;

  final String robotId;
  final ConnectStatus status;

  final String baseUrl;

  const ConnectState({
    this.robotId = '',
    this.status = ConnectStatus.editing,
    this.baseUrl = '',
  });

  bool get canConnect => robotId.length == idLength;
}
