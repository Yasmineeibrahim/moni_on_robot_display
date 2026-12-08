import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:moni_on_robot_display/onboarding and connection/cubits/connect_event.dart';
import 'package:moni_on_robot_display/onboarding and connection/cubits/connect_state.dart';

/// Handles the robot ID typed on the connect screen.
class ConnectBloc extends Bloc<ConnectEvent, ConnectState> {
  /// [initialId] is the last robot ID that worked ('' if none).
  ConnectBloc({String initialId = ''})
      : super(ConnectState(robotId: initialId)) {
    on<ConnectIdChanged>(
      (event, emit) => emit(ConnectState(robotId: event.id)),
    );
    on<ConnectSubmitted>((event, emit) {
      if (!state.canConnect) return;
      emit(ConnectState(
        robotId: state.robotId,
        status: ConnectStatus.connected,
      ));
    });
  }
}
