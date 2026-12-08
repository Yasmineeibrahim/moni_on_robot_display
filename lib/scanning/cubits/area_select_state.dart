import 'dart:typed_data';
import 'dart:ui';

import 'package:moni_on_robot_display/models/map_info.dart';

enum AreaSelectStatus { loading, ready, failed }

class AreaSelectState {
  final AreaSelectStatus status;
  final MapInfo? map;
  final Uint8List? image;

  /// Corners of the area in map metres, in the order they were tapped.
  final List<Offset> corners;

  const AreaSelectState({
    this.status = AreaSelectStatus.loading,
    this.map,
    this.image,
    this.corners = const [],
  });

  /// An area needs at least three corners.
  bool get canStart => corners.length >= 3;

  AreaSelectState copyWith({
    AreaSelectStatus? status,
    MapInfo? map,
    Uint8List? image,
    List<Offset>? corners,
  }) {
    return AreaSelectState(
      status: status ?? this.status,
      map: map ?? this.map,
      image: image ?? this.image,
      corners: corners ?? this.corners,
    );
  }
}
