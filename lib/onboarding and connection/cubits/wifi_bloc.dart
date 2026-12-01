import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:moni_on_robot_display/onboarding and connection/cubits/wifi_event.dart';
import 'package:moni_on_robot_display/onboarding and connection/cubits/wifi_state.dart';

/// Holds the Wi-Fi name and password the user types for the robot.
class WifiBloc extends Bloc<WifiEvent, WifiState> {
  WifiBloc() : super(const WifiState()) {
    on<WifiNameChanged>((event, emit) =>
        emit(state.copyWith(ssid: event.ssid, status: WifiStatus.editing)));
    on<WifiPasswordChanged>((event, emit) => emit(
        state.copyWith(password: event.password, status: WifiStatus.editing)));
    on<WifiSubmitted>((event, emit) {
      if (!state.canSubmit) return;
      emit(state.copyWith(status: WifiStatus.submitted));
    });
  }
}
