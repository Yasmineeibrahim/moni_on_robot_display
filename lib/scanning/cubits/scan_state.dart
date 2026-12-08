import 'package:moni_on_robot_display/models/scan_progress.dart';

enum ScanStatus {
  ready,

  /// Whole-area scan: waiting for the user to confirm the warning.
  confirming,

  /// The command was sent; waiting for the robot to really start.
  starting,

  running,
  finished,
  startFailed,
}

class ScanState {
  final ScanStatus status;

  /// Why the scan did not start (when [status] is startFailed).
  final String message;

  /// Latest report from the robot while scanning.
  final ScanProgress progress;

  /// True after the user pressed Pause.
  final bool paused;

  const ScanState(
    this.status, {
    this.message = '',
    this.progress = const ScanProgress(),
    this.paused = false,
  });

  /// The record button works until a scan is running.
  bool get canStart =>
      status == ScanStatus.ready || status == ScanStatus.startFailed;

  ScanState copyWith({
    ScanStatus? status,
    String? message,
    ScanProgress? progress,
    bool? paused,
  }) {
    return ScanState(
      status ?? this.status,
      message: message ?? this.message,
      progress: progress ?? this.progress,
      paused: paused ?? this.paused,
    );
  }
}
