enum RobotWifiStatusKind {
  idle,
  connecting,
  connected,
  failed,
  wrongId,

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
  /// `failed` or `wrong_id`. Anything unknown counts as still working.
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
      'idle' => const RobotWifiStatus(RobotWifiStatusKind.idle),
      _ => const RobotWifiStatus(RobotWifiStatusKind.connecting),
    };
  }

  /// True when nothing more will change.
  bool get isFinal =>
      kind == RobotWifiStatusKind.connected ||
      kind == RobotWifiStatusKind.failed ||
      kind == RobotWifiStatusKind.wrongId ||
      kind == RobotWifiStatusKind.linkLost;
}
