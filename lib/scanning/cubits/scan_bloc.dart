import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:moni_on_robot_display/scanning/cubits/scan_event.dart';
import 'package:moni_on_robot_display/scanning/cubits/scan_state.dart';
import 'package:moni_on_robot_display/scanning/services/robot_service.dart';

/// Connects the iPad to the Raspberry Pi and starts the robot's exploration.
class ScanBloc extends Bloc<ScanEvent, ScanState> {
  final RobotService _robot;

  ScanBloc(this._robot) : super(const ScanState(ScanStatus.connecting)) {
    on<ScanConnectRequested>((event, emit) async {
      emit(const ScanState(ScanStatus.connecting));
      final bool ok = await _robot.connect();
      emit(ScanState(ok ? ScanStatus.connected : ScanStatus.connectionFailed));
    });

    on<ScanStartRequested>((event, emit) async {
      if (!state.canStart) return;
      emit(const ScanState(ScanStatus.starting));
      final bool ok = await _robot.startScan();
      emit(ScanState(ok ? ScanStatus.scanning : ScanStatus.startFailed));
    });
  }

  @override
  Future<void> close() {
    _robot.dispose();
    return super.close();
  }
}
