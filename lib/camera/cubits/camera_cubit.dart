import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:moni_on_robot_display/camera/cubits/camera_state.dart';
import 'package:moni_on_robot_display/camera/services/camera_stream_service.dart';
import 'package:moni_on_robot_display/scanning/services/robot_service.dart';
import 'package:moni_on_robot_display/services/robot_address_store.dart';

class CameraCubit extends Cubit<CameraState> {
  static const Duration _retry = Duration(seconds: 3);
  static const Duration _poll = Duration(seconds: 1);
  static const double _lidarHz = 10;
  static const double _cameraHz = 8;
  static const double _imuHz = 25;

  final CameraStreamService _stream = CameraStreamService();
  final RobotAddressStore _store;
  RobotService? _robot;

  CameraCubit({RobotAddressStore? store})
      : _store = store ?? RobotAddressStore(),
        super(const CameraState());

  Future<void> start() async {
    final String baseUrl = await _store.load() ?? RobotService.defaultBaseUrl;
    if (isClosed) return;
    _robot = RobotService(baseUrl: baseUrl);
    _watchHealth();
    _watchFrames(baseUrl);
  }

  Future<void> _watchFrames(String baseUrl) async {
    while (!isClosed) {
      try {
        await for (final frame in _stream.frames(baseUrl)) {
          if (isClosed) return;
          emit(state.withFrame(frame));
        }
      } catch (_) {}
      if (isClosed) return;
      emit(state.offline());
      await Future.delayed(_retry);
    }
  }

  Future<void> _watchHealth() async {
    while (!isClosed) {
      final Map<String, dynamic>? json = await _robot?.fetchState();
      if (isClosed) return;
      final Object? rates = json?['hz'];
      int percent(String key, double expected) {
        final Object? value = rates is Map ? rates[key] : null;
        if (value is! num) return 0;
        return (value / expected * 100).round().clamp(0, 100);
      }

      emit(state.withHealth(
        lidar: percent('scan', _lidarHz),
        camera: percent('caminfo', _cameraHz),
        imu: percent('imu', _imuHz),
      ));
      await Future.delayed(_poll);
    }
  }

  @override
  Future<void> close() {
    _stream.close();
    _robot?.dispose();
    return super.close();
  }
}
