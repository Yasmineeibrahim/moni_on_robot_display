sealed class ScanEvent {
  const ScanEvent();
}

/// Try to reach the Raspberry Pi (on screen open, and on retry).
class ScanConnectRequested extends ScanEvent {
  const ScanConnectRequested();
}

/// The user held the record button long enough: make the robot explore.
class ScanStartRequested extends ScanEvent {
  const ScanStartRequested();
}
