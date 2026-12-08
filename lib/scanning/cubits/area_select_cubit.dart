import 'dart:ui';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:moni_on_robot_display/models/map_info.dart';
import 'package:moni_on_robot_display/scanning/cubits/area_select_state.dart';
import 'package:moni_on_robot_display/scanning/services/robot_service.dart';

/// Loads the robot's map and collects the corners of the area to scan.
class AreaSelectCubit extends Cubit<AreaSelectState> {
  final RobotService _robot;

  AreaSelectCubit(this._robot) : super(const AreaSelectState());

  Future<void> load() async {
    emit(const AreaSelectState());
    final Map<String, dynamic>? json = await _robot.fetchState();
    final MapInfo? info = MapInfo.fromJson(json?['map']);
    final image = info == null ? null : await _robot.fetchMap();
    if (isClosed) return;
    if (info == null || image == null) {
      emit(const AreaSelectState(status: AreaSelectStatus.failed));
      return;
    }
    emit(AreaSelectState(
      status: AreaSelectStatus.ready,
      map: info,
      image: image,
    ));
  }

  /// A tap on the map picture, in picture pixels.
  void tapped(Offset pixel) {
    final MapInfo? map = state.map;
    if (map == null) return;
    emit(state.copyWith(corners: [...state.corners, map.pixelToWorld(pixel)]));
  }

  void undo() {
    if (state.corners.isEmpty) return;
    emit(state.copyWith(
      corners: state.corners.sublist(0, state.corners.length - 1),
    ));
  }

  void clear() => emit(state.copyWith(corners: const []));

  @override
  Future<void> close() {
    _robot.dispose();
    return super.close();
  }
}
