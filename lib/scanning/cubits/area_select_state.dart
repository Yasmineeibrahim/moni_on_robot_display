import 'dart:ui';

enum AreaSelectStatus { loading, ready, failed }

class AreaSelectState {
  static const double minScale = 30;
  static const double maxScale = 400;
  static const double defaultScale = 100;

  final AreaSelectStatus status;

  final String message;

  final Offset? robot;
  final double yaw;

  final List<Offset> corners;

  final bool polygonMode;

  final double scale;

  const AreaSelectState({
    this.status = AreaSelectStatus.loading,
    this.message = '',
    this.robot,
    this.yaw = 0,
    this.corners = const [],
    this.polygonMode = false,
    this.scale = defaultScale,
  });

  bool get canStart => corners.length >= 3;

  List<Offset> get worldCorners {
    final Offset origin = robot ?? Offset.zero;
    return [for (final Offset c in corners) c + origin];
  }

  AreaSelectState copyWith({
    AreaSelectStatus? status,
    Offset? robot,
    double? yaw,
    List<Offset>? corners,
    bool? polygonMode,
    double? scale,
  }) {
    return AreaSelectState(
      status: status ?? this.status,
      message: message,
      robot: robot ?? this.robot,
      yaw: yaw ?? this.yaw,
      corners: corners ?? this.corners,
      polygonMode: polygonMode ?? this.polygonMode,
      scale: scale ?? this.scale,
    );
  }
}
