sealed class ScanEvent {
  const ScanEvent();
}

/// The user held the record button long enough: start the scan.
class ScanStartRequested extends ScanEvent {
  const ScanStartRequested();
}

/// The user confirmed the "whole area" warning.
class ScanStartConfirmed extends ScanEvent {
  const ScanStartConfirmed();
}

/// The user cancelled the "whole area" warning.
class ScanStartCancelled extends ScanEvent {
  const ScanStartCancelled();
}

class ScanPauseRequested extends ScanEvent {
  const ScanPauseRequested();
}

class ScanResumeRequested extends ScanEvent {
  const ScanResumeRequested();
}

/// "Enough": finish an area scan now.
class ScanFinishRequested extends ScanEvent {
  const ScanFinishRequested();
}

/// The big red STOP button.
class ScanStopRequested extends ScanEvent {
  const ScanStopRequested();
}
