enum RobotFindKind {
  found,

  wrongId,

  notFound,
}

class RobotFindResult {
  final RobotFindKind kind;

  final String baseUrl;

  const RobotFindResult(this.kind, {this.baseUrl = ''});

  static const RobotFindResult notFound =
      RobotFindResult(RobotFindKind.notFound);
  static const RobotFindResult wrongId = RobotFindResult(RobotFindKind.wrongId);
}
