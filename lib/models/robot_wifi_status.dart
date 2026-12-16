enum RobotWifiStatusKind {
  idle,
  connecting,

  verified,
  connected,
  failed,
  wrongId,

  locked,

  linkLost,
}

class RobotWifiStatus {
  final RobotWifiStatusKind kind;

  final String ip;

  const RobotWifiStatus(this.kind, {this.ip = ''});

  static const RobotWifiStatus linkLost =
      RobotWifiStatus(RobotWifiStatusKind.linkLost);

  factory RobotWifiStatus.parse(String text) {
    final String value = text.trim();
    if (value.startsWith('connected:')) {
      return RobotWifiStatus(
        RobotWifiStatusKind.connected,
        ip: value.substring('connected:'.length).trim(),
      );
    }
    return switch (value) {
      'failed' => const RobotWifiStatus(RobotWifiStatusKind.failed),
      'wrong_id' => const RobotWifiStatus(RobotWifiStatusKind.wrongId),
      'verified' => const RobotWifiStatus(RobotWifiStatusKind.verified),
      'locked' => const RobotWifiStatus(RobotWifiStatusKind.locked),
      'idle' => const RobotWifiStatus(RobotWifiStatusKind.idle),
      _ => const RobotWifiStatus(RobotWifiStatusKind.connecting),
    };
  }

  bool get isFinal =>
      kind == RobotWifiStatusKind.connected ||
      kind == RobotWifiStatusKind.failed ||
      kind == RobotWifiStatusKind.wrongId ||
      kind == RobotWifiStatusKind.locked ||
      kind == RobotWifiStatusKind.linkLost;
}
