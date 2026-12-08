/// The robot was already reached while setting up its Wi-Fi, so the scan
/// screen starts ready and shows no connection feedback.
enum ScanStatus { ready, starting, scanning, startFailed }

class ScanState {
  final ScanStatus status;

  const ScanState(this.status);

  /// The record button works until a scan is running.
  bool get canStart =>
      status == ScanStatus.ready || status == ScanStatus.startFailed;
}
