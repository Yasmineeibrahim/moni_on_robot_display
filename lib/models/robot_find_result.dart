enum RobotFindKind {
  /// A robot with the typed ID answered.
  found,

  /// Only robots with a different ID answered.
  wrongId,

  /// No robot answered on this Wi-Fi.
  notFound,
}

class RobotFindResult {
  final RobotFindKind kind;

  /// The robot's address, e.g. http://192.168.1.20:8080 (when [kind] is found).
  final String baseUrl;

  const RobotFindResult(this.kind, {this.baseUrl = ''});

  static const RobotFindResult notFound =
      RobotFindResult(RobotFindKind.notFound);
  static const RobotFindResult wrongId = RobotFindResult(RobotFindKind.wrongId);
}
