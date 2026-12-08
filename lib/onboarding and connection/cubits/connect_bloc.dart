import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:moni_on_robot_display/models/robot_find_result.dart';
import 'package:moni_on_robot_display/onboarding and connection/cubits/connect_event.dart';
import 'package:moni_on_robot_display/onboarding and connection/cubits/connect_state.dart';
import 'package:moni_on_robot_display/services/robot_address_store.dart';
import 'package:moni_on_robot_display/services/robot_finder.dart';

/// Handles the robot ID typed on the connect screen and looks for the robot
/// on the Wi-Fi before any Bluetooth setup.
class ConnectBloc extends Bloc<ConnectEvent, ConnectState> {
  final RobotFinder _finder;
  final RobotAddressStore _store;

  /// [initialId] is the last robot ID that worked ('' if none).
  ConnectBloc({
    String initialId = '',
    RobotFinder? finder,
    RobotAddressStore? store,
  })  : _finder = finder ?? RobotFinder(),
        _store = store ?? RobotAddressStore(),
        super(ConnectState(robotId: initialId)) {
    on<ConnectIdChanged>(
      (event, emit) => emit(ConnectState(robotId: event.id)),
    );

    on<ConnectSubmitted>((event, emit) async {
      if (!state.canConnect || state.status == ConnectStatus.searching) return;
      final String id = state.robotId;
      emit(ConnectState(robotId: id, status: ConnectStatus.searching));

      final RobotFindResult result = await _finder.find(id);
      if (isClosed) return;

      switch (result.kind) {
        case RobotFindKind.found:
          await _store.save(result.baseUrl);
          await _store.saveRobotId(id);
          emit(ConnectState(
            robotId: id,
            status: ConnectStatus.found,
            baseUrl: result.baseUrl,
          ));
        case RobotFindKind.wrongId:
          emit(ConnectState(robotId: id, status: ConnectStatus.wrongId));
        case RobotFindKind.notFound:
          emit(ConnectState(robotId: id, status: ConnectStatus.notFound));
      }
    });

    on<ConnectBluetoothRequested>((event, emit) {
      if (!state.canConnect || state.status == ConnectStatus.searching) return;
      emit(ConnectState(
          robotId: state.robotId, status: ConnectStatus.bluetooth));
    });
  }

  @override
  Future<void> close() {
    _finder.dispose();
    return super.close();
  }
}
