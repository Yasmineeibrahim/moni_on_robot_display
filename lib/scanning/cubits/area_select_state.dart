import 'dart:ui';

enum AreaSelectStatus { loading, ready, failed }

class AreaSelectState {
  /// Pixels per metre limits of the editor (the zoom).
  static const double minScale = 30;
  static const double maxScale = 400;
  static const double defaultScale = 100;

  final AreaSelectStatus status;

  /// Why it failed (when [status] is failed).
  final String message;

  /// Where the robot is on its map in metres (null when it did not say) and
  /// its heading in radians. The area is measured from the robot.
  final Offset? robot;
  final double yaw;

  /// Corners of the area in metres from the robot (x right, y up). A
  /// rectangle is always 4 corners: top-left, top-right, bottom-right,
  /// bottom-left.
  final List<Offset> corners;

  /// False: a rectangle. True: any polygon with 3 or more corners.
  final bool polygonMode;

  /// Pixels per metre.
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

  /// An area needs at least three corners.
  bool get canStart => corners.length >= 3;

  /// The corners on the robot's map (what the robot is sent).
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
