enum RobotWifiStatusKind {
  idle,
  connecting,

  /// The robot accepted the robot ID we sent.
  verified,
  connected,
  failed,
  wrongId,

  /// Too many wrong IDs: the robot refuses everything for a minute.
  locked,

  /// The Bluetooth link dropped while we were waiting for the robot.
  linkLost,
}

/// What the robot reports while it joins a Wi-Fi.
class RobotWifiStatus {
  final RobotWifiStatusKind kind;

  /// The robot's address on the Wi-Fi (only when [kind] is connected).
  final String ip;

  const RobotWifiStatus(this.kind, {this.ip = ''});

  static const RobotWifiStatus linkLost =
      RobotWifiStatus(RobotWifiStatusKind.linkLost);

  /// Reads the robot's status text: `idle`, `connecting`, `connected:<ip>`,
  /// `verified`, `failed`, `wrong_id` or `locked`. Anything unknown counts as still working.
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

  /// True when nothing more will change.
  bool get isFinal =>
      kind == RobotWifiStatusKind.connected ||
      kind == RobotWifiStatusKind.failed ||
      kind == RobotWifiStatusKind.wrongId ||
      kind == RobotWifiStatusKind.locked ||
      kind == RobotWifiStatusKind.linkLost;
}
