import 'dart:ui';

import 'package:moni_on_robot_display/models/map_info.dart';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:moni_on_robot_display/models/scan_progress.dart';
import 'package:moni_on_robot_display/scanning/cubits/scan_event.dart';
import 'package:moni_on_robot_display/scanning/cubits/scan_state.dart';
import 'package:moni_on_robot_display/scanning/models/map_readiness.dart';
import 'package:moni_on_robot_display/scanning/models/scan_mode.dart';
import 'package:moni_on_robot_display/scanning/services/robot_service.dart';

/// Starts the robot's exploration, waits until the robot confirms it, then
/// follows the scan until it ends.
class ScanBloc extends Bloc<ScanEvent, ScanState> {
  static const Duration _pollEvery = Duration(milliseconds: 500);
  static const Duration _startTimeout = Duration(seconds: 3);

  /// How long the robot may report "not scanning" before the scan counts as
  /// over. It can briefly report another mode (planning, switching phases),
  /// which must not end the scan.
  static const Duration _idleGrace = Duration(seconds: 8);

  final RobotService _robot;
  final ScanMode mode;

  /// Corners of the area in map metres (for a specific-area scan).
  final List<Offset> polygon;

  ScanBloc(
    this._robot, {
    required this.mode,
    this.polygon = const [],
  }) : super(const ScanState(ScanStatus.ready)) {
    on<ScanStartRequested>((event, emit) async {
      if (!state.canStart) return;
      if (mode == ScanMode.wholeArea) {
        emit(const ScanState(ScanStatus.confirming));
      } else {
        await _start(emit);
      }
    });

    on<ScanStartConfirmed>((event, emit) async {
      if (state.status == ScanStatus.confirming) await _start(emit);
    });

    on<ScanStartCancelled>((event, emit) {
      if (state.status == ScanStatus.confirming) {
        emit(const ScanState(ScanStatus.ready));
      }
    });

    on<ScanPauseRequested>((event, emit) async {
      if (await _robot.sendNav({'cmd': 'pause'}) && !isClosed) {
        emit(state.copyWith(paused: true));
      }
    });

    on<ScanResumeRequested>((event, emit) async {
      if (await _robot.sendNav({'cmd': 'resume'}) && !isClosed) {
        emit(state.copyWith(paused: false));
      }
    });

    on<ScanFinishRequested>((event, emit) async {
      await _robot.sendNav({'cmd': 'area_finish'});
    });

    on<ScanStopRequested>((event, emit) async {
      await _robot.stop();
    });
  }

  Map<String, dynamic> get _startCommand => mode == ScanMode.wholeArea
      ? {'cmd': 'explore'}
      : {
          'cmd': 'explore_area',
          'poly': [
            for (final Offset p in polygon) [_round(p.dx), _round(p.dy)],
          ],
          'return': true,
          'record3d': true,
        };

  static double _round(double value) => (value * 1000).round() / 1000;

  Future<void> _start(Emitter<ScanState> emit) async {
    emit(const ScanState(ScanStatus.starting));

    final MapReadiness map = await _robot.ensureMap();
    if (isClosed) return;
    if (map != MapReadiness.ready) {
      emit(ScanState(ScanStatus.startFailed, message: map.failureText));
      return;
    }

    if (!await _robot.sendNav(_startCommand)) {
      if (isClosed) return;
      emit(const ScanState(
        ScanStatus.startFailed,
        message: 'Could not reach the robot. Is the iPad on the same Wi-Fi?',
      ));
      return;
    }

    // "started" only counts once the robot says it is exploring
    ScanProgress? last;
    final DateTime deadline = DateTime.now().add(_startTimeout);
    while (!isClosed && DateTime.now().isBefore(deadline)) {
      await Future.delayed(_pollEvery);
      final Map<String, dynamic>? json = await _robot.fetchState();
      if (json == null) continue;
      last = ScanProgress.fromState(json);
      if (last.isActive) {
        if (isClosed) return;
        emit(ScanState(
          ScanStatus.running,
          progress: last,
          startedAt: DateTime.now(),
        ));
        _refreshMap(emit, json);
        await _follow(emit);
        return;
      }
    }
    if (isClosed) return;
    emit(ScanState(
      ScanStatus.startFailed,
      message: last?.failureText ?? 'The robot did not answer.',
    ));
  }

  /// Follows the scan until the robot is no longer scanning.
  Future<void> _follow(Emitter<ScanState> emit) async {
    DateTime? idleSince;
    String? session = state.progress.session;
    while (!isClosed) {
      await Future.delayed(_pollEvery);
      if (isClosed) return;
      final Map<String, dynamic>? json = await _robot.fetchState();
      if (json == null || isClosed) continue;
      final ScanProgress progress = ScanProgress.fromState(json);
      session = progress.session ?? session;
      final String? recording = session;
      if (recording != null && state.scanAreaM2 == null) {
        final double? area = await _robot.fetchScanArea(recording);
        if (isClosed) return;
        if (area != null) emit(state.copyWith(scanAreaM2: area));
      }
      idleSince = (progress.isActive || state.paused)
          ? null
          : (idleSince ?? DateTime.now());
      if (idleSince != null &&
          DateTime.now().difference(idleSince) >= _idleGrace) {
        emit(state.copyWith(status: ScanStatus.finished, progress: progress));
        return;
      }
      emit(state.copyWith(progress: progress));
      _refreshMap(emit, json);
    }
  }

  bool _loadingMap = false;

  /// Downloads the map picture when the robot has a new one (its `seq`
  /// changed). Runs in the background so the polling never waits for it.
  void _refreshMap(Emitter<ScanState> emit, Map<String, dynamic> json) {
    final MapInfo? info = MapInfo.fromJson(json['map']);
    if (info == null || _loadingMap) return;
    if (state.mapImage != null && info.seq == state.mapInfo?.seq) return;
    _loadingMap = true;
    _robot.fetchMap().then((picture) {
      _loadingMap = false;
      if (picture == null || isClosed || emit.isDone) return;
      // the whole map's floor is only this scan's area when exploring it all
      final bool counted = picture.freeCells > 0;
      emit(state.copyWith(
        mapImage: picture.png,
        mapInfo: info,
        mapAreaM2: counted && mode == ScanMode.wholeArea
            ? picture.freeCells * info.resolution * info.resolution
            : null,
        mapPoints: counted ? picture.wallCells : null,
      ));
    });
  }

  @override
  Future<void> close() {
    _robot.dispose();
    return super.close();
  }
}
