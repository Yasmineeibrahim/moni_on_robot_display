import 'dart:typed_data';

import 'package:moni_on_robot_display/models/map_info.dart';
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

  /// When the scan was confirmed started (for the elapsed time).
  final DateTime? startedAt;

  /// The live map picture and where it sits in the world.
  final Uint8List? mapImage;
  final MapInfo? mapInfo;

  /// Open floor mapped in square metres, and wall points on the map, both
  /// counted from the map picture.
  final double? mapAreaM2;
  final int? mapPoints;

  /// The robot's own area figure for the scan it is recording.
  final double? scanAreaM2;

  const ScanState(
    this.status, {
    this.message = '',
    this.progress = const ScanProgress(),
    this.paused = false,
    this.startedAt,
    this.mapImage,
    this.mapInfo,
    this.mapAreaM2,
    this.mapPoints,
    this.scanAreaM2,
  });

  /// The record button works until a scan is running.
  bool get canStart =>
      status == ScanStatus.ready || status == ScanStatus.startFailed;

  /// True while the progress screen is shown (running, or just finished).
  bool get isScanning =>
      status == ScanStatus.running || status == ScanStatus.finished;

  ScanState copyWith({
    ScanStatus? status,
    String? message,
    ScanProgress? progress,
    bool? paused,
    DateTime? startedAt,
    Uint8List? mapImage,
    MapInfo? mapInfo,
    double? mapAreaM2,
    int? mapPoints,
    double? scanAreaM2,
  }) {
    return ScanState(
      status ?? this.status,
      message: message ?? this.message,
      progress: progress ?? this.progress,
      paused: paused ?? this.paused,
      startedAt: startedAt ?? this.startedAt,
      mapImage: mapImage ?? this.mapImage,
      mapInfo: mapInfo ?? this.mapInfo,
      mapAreaM2: mapAreaM2 ?? this.mapAreaM2,
      mapPoints: mapPoints ?? this.mapPoints,
      scanAreaM2: scanAreaM2 ?? this.scanAreaM2,
    );
  }
}
