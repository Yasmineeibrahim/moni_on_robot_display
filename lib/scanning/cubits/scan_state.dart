enum ScanStatus {
  connecting,
  connected,
  connectionFailed,
  starting,
  scanning,
  startFailed,
}

class ScanState {
  final ScanStatus status;

  const ScanState(this.status);

  /// The record button only works when the robot is reachable.
  bool get canStart =>
      status == ScanStatus.connected || status == ScanStatus.startFailed;

  bool get canRetryConnection => status == ScanStatus.connectionFailed;

  bool get hasError =>
      status == ScanStatus.connectionFailed || status == ScanStatus.startFailed;

  String get message => switch (status) {
        ScanStatus.connecting => 'Connecting to robot...',
        ScanStatus.connected => 'Robot connected',
        ScanStatus.connectionFailed => 'Robot not found. Tap to retry',
        ScanStatus.starting => 'Starting scan...',
        ScanStatus.scanning => 'Robot is exploring',
        ScanStatus.startFailed => 'Could not start the scan. Try again',
      };
}
