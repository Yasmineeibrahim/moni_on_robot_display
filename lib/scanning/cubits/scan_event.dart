sealed class ScanEvent {
  const ScanEvent();
}

/// The user held the record button long enough: make the robot explore.
class ScanStartRequested extends ScanEvent {
  const ScanStartRequested();
}
