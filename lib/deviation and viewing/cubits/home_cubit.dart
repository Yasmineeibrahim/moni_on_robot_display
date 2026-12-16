import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:moni_on_robot_display/deviation and viewing/cubits/home_state.dart';
import 'package:moni_on_robot_display/scanning/services/robot_service.dart';
import 'package:moni_on_robot_display/services/robot_address_store.dart';

/// What is selected on the home screen.
class HomeCubit extends Cubit<HomeState> {
  final RobotAddressStore _store;

  HomeCubit({RobotAddressStore? store})
      : _store = store ?? RobotAddressStore(),
        super(const HomeState());

  Future<String> robotUrl() async =>
      await _store.load() ?? RobotService.defaultBaseUrl;

  void showView(ModelView view) => emit(state.copyWith(view: view));

  void selectTool(ModelTool tool) => emit(state.copyWith(tool: tool));

  void selectNav(int index) => emit(state.copyWith(navIndex: index));
}
