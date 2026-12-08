import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:moni_on_robot_display/onboarding and connection/cubits/loading_event.dart';
import 'package:moni_on_robot_display/onboarding and connection/cubits/loading_state.dart';
import 'package:moni_on_robot_display/scanning/services/robot_service.dart';
import 'package:moni_on_robot_display/services/robot_ble_service.dart';
import 'package:moni_on_robot_display/services/robot_ble_exception.dart';

/// Gives the robot its Wi-Fi over Bluetooth and learns the robot's address.
class LoadingBloc extends Bloc<LoadingEvent, LoadingState> {
  final RobotBleService _ble;

  LoadingBloc(this._ble) : super(const LoadingState(LoadingStatus.loading)) {
    on<LoadingStarted>((event, emit) async {
      try {
        final String ip = await _ble.provisionWifi(
          robotId: event.robotId,
          ssid: event.ssid,
          password: event.password,
        );
        emit(LoadingState(
          LoadingStatus.done,
          baseUrl: 'http://$ip:${RobotService.port}',
        ));
      } on RobotBleException catch (e) {
        emit(LoadingState(LoadingStatus.failed, error: e.message));
      }
    });
  }
}
