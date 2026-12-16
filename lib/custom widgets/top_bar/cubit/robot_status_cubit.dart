import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:moni_on_robot_display/custom widgets/top_bar/cubit/robot_status_state.dart';
import 'package:moni_on_robot_display/scanning/services/robot_service.dart';
import 'package:moni_on_robot_display/services/robot_address_store.dart';

class RobotStatusCubit extends Cubit<RobotStatusState> {
  static const Duration _every = Duration(seconds: 2);
  static const int _missesAllowed = 1;

  final RobotAddressStore _store;
  RobotService? _robot;
  Timer? _timer;
  int _misses = 0;

  RobotStatusCubit({RobotAddressStore? store})
      : _store = store ?? RobotAddressStore(),
        super(const RobotStatusState());

  Future<void> check() async {
    final String baseUrl = await _store.load() ?? RobotService.defaultBaseUrl;
    if (isClosed) return;
    if (_robot?.baseUrl != baseUrl) {
      _robot?.dispose();
      _robot = RobotService(baseUrl: baseUrl);
    }

    final Map<String, dynamic>? json = await _robot!.fetchState();
    if (isClosed) return;

    if (json != null) {
      _misses = 0;
      emit(_read(json));
    } else if (++_misses > _missesAllowed) {
      emit(const RobotStatusState());
    }
    _timer = Timer(_every, check);
  }

  RobotStatusState _read(Map<String, dynamic> json) {
    final Object? base = json['base'];
    if (base is! Map) return const RobotStatusState(connected: true);

    final Object? volts = base['batt'];
    final Object? faults = base['faults'];
    final Object? stall = base['stall'];

    final bool broken =
        base['drv'] == false || (faults is num && faults.toInt() & 7 != 0);
    final int stalled = stall is List
        ? stall.where((wheel) => wheel != 0 && wheel != false).length
        : 0;

    return RobotStatusState(
      connected: true,
      volts: volts is num ? volts.toDouble() : null,
      wheels: broken ? 0 : (100 - stalled * 25).clamp(0, 100),
    );
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    _robot?.dispose();
    return super.close();
  }
}
