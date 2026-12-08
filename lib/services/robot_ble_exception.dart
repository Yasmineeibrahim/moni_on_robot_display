class RobotBleException implements Exception {
  final String message;

  const RobotBleException(this.message);

  @override
  String toString() => message;
}
