sealed class ScanEvent {
  const ScanEvent();
}

class ScanStartRequested extends ScanEvent {
  const ScanStartRequested();
}

class ScanStartConfirmed extends ScanEvent {
  const ScanStartConfirmed();
}

class ScanStartCancelled extends ScanEvent {
  const ScanStartCancelled();
}

class ScanPauseRequested extends ScanEvent {
  const ScanPauseRequested();
}

class ScanResumeRequested extends ScanEvent {
  const ScanResumeRequested();
}

class ScanFinishRequested extends ScanEvent {
  const ScanFinishRequested();
}

class ScanStopRequested extends ScanEvent {
  const ScanStopRequested();
}

class ScanAgainRequested extends ScanEvent {
  const ScanAgainRequested();
}
