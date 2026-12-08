import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:moni_on_robot_display/services/robot_address_store.dart';
import 'package:moni_on_robot_display/settings/cubits/settings_state.dart';

/// Loads the robot address saved by the Wi-Fi setup.
class SettingsCubit extends Cubit<SettingsState> {
  final RobotAddressStore _store;

  SettingsCubit({RobotAddressStore? store})
      : _store = store ?? RobotAddressStore(),
        super(const SettingsState());

  Future<void> load() async {
    final String? saved = await _store.load();
    final Uri? uri = saved == null ? null : Uri.tryParse(saved);
    if (isClosed || uri == null || uri.host.isEmpty) return;
    emit(SettingsState(ip: uri.host, port: uri.port));
  }
}
