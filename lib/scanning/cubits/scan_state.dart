import 'dart:typed_data';

import 'package:moni_on_robot_display/models/map_info.dart';
import 'package:moni_on_robot_display/models/scan_progress.dart';

enum ScanStatus {
  ready,

  confirming,

  starting,

  running,
  finished,
  startFailed,
}

class ScanState {
  final ScanStatus status;

  final String message;

  final ScanProgress progress;

  final bool paused;

  final DateTime? startedAt;

  final Uint8List? mapImage;
  final MapInfo? mapInfo;

  final double? mapAreaM2;
  final int? mapPoints;

  final double? scanAreaM2;

  final String? session;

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
    this.session,
  });

  bool get canStart =>
      status == ScanStatus.ready || status == ScanStatus.startFailed;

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
    String? session,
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
      session: session ?? this.session,
    );
  }
}
