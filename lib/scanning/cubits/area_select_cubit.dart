import 'dart:ui';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:moni_on_robot_display/models/scan_progress.dart';
import 'package:moni_on_robot_display/scanning/cubits/area_select_state.dart';
import 'package:moni_on_robot_display/scanning/models/map_readiness.dart';
import 'package:moni_on_robot_display/scanning/services/robot_service.dart';

/// Holds the area being edited around the robot: a rectangle or a polygon,
/// in metres from the robot. All the geometry of dragging lives here.
class AreaSelectCubit extends Cubit<AreaSelectState> {
  static const double _snap = 0.05;
  static const double _minSide = 0.2;

  /// A new area: a 2 m square around the robot.
  static const List<Offset> _defaultCorners = [
    Offset(-1, 1),
    Offset(1, 1),
    Offset(1, -1),
    Offset(-1, -1),
  ];

  final RobotService _robot;

  /// What the finger is dragging right now (not shown, so not in the state).
  int? _cornerDrag;
  int? _edgeDrag;
  double _baseScale = AreaSelectState.defaultScale;

  AreaSelectCubit(this._robot) : super(const AreaSelectState());

  /// Gets the robot's map ready first (a new one on the first scan), so that
  /// the area is measured on the map it will scan. Then reads where the robot
  /// is and shows the default area around it.
  Future<void> load() async {
    emit(const AreaSelectState());
    final MapReadiness map = await _robot.ensureMap();
    if (isClosed) return;
    final Map<String, dynamic>? json =
        map == MapReadiness.ready ? await _robot.fetchState() : null;
    if (isClosed) return;
    if (json == null) {
      emit(AreaSelectState(
        status: AreaSelectStatus.failed,
        message: map == MapReadiness.ready
            ? MapReadiness.unreachable.failureText
            : map.failureText,
      ));
      return;
    }
    final ScanProgress progress = ScanProgress.fromState(json);
    emit(AreaSelectState(
      status: AreaSelectStatus.ready,
      robot: progress.pose,
      yaw: progress.yaw,
      corners: _defaultCorners,
    ));
  }

  void reset() => emit(state.copyWith(
        corners: _defaultCorners,
        polygonMode: false,
        scale: AreaSelectState.defaultScale,
      ));

  /// Switching to a rectangle squares the area off to its bounding box.
  void setPolygonMode(bool polygon) {
    if (polygon == state.polygonMode) return;
    emit(state.copyWith(
      polygonMode: polygon,
      corners: polygon ? state.corners : _boundingBox(state.corners),
    ));
  }

  // ----- zoom -----

  void zoomBy(double factor) => _setScale(state.scale * factor);

  void _setScale(double value) => emit(state.copyWith(
        scale: value.clamp(AreaSelectState.minScale, AreaSelectState.maxScale),
      ));

  void pinchStart() => _baseScale = state.scale;

  /// [factor] is the pinch size since it started.
  void pinchUpdate(double factor) => _setScale(_baseScale * factor);

  // ----- dragging -----

  /// A finger went down at [point] (metres). Picks up a corner or the middle
  /// of a side when one is within [radius] metres. Returns true if it did.
  bool grab(Offset point, double radius) {
    _cornerDrag = null;
    _edgeDrag = null;
    final List<Offset> c = state.corners;
    if (c.isEmpty) return false;

    int? nearest;
    double best = radius;
    for (int i = 0; i < c.length; i++) {
      final double d = (c[i] - point).distance;
      if (d <= best) {
        best = d;
        nearest = i;
      }
    }
    if (nearest != null) {
      _cornerDrag = nearest;
      return true;
    }

    best = radius;
    int? edge;
    for (int i = 0; i < c.length; i++) {
      final double d = (midpoint(i) - point).distance;
      if (d <= best) {
        best = d;
        edge = i;
      }
    }
    if (edge == null) return false;

    if (state.polygonMode) {
      // dragging the middle of a side pulls out a new corner
      final List<Offset> next = [...c]..insert(edge + 1, midpoint(edge));
      emit(state.copyWith(corners: next));
      _cornerDrag = edge + 1;
    } else {
      _edgeDrag = edge;
    }
    return true;
  }

  bool get isDragging => _cornerDrag != null || _edgeDrag != null;

  void release() {
    _cornerDrag = null;
    _edgeDrag = null;
  }

  /// The finger moved to [point] (metres).
  void dragTo(Offset point) {
    final Offset p = Offset(_round(point.dx), _round(point.dy));
    final int? corner = _cornerDrag;
    final int? edge = _edgeDrag;

    if (corner != null) {
      if (state.polygonMode) {
        final List<Offset> next = [...state.corners]..[corner] = p;
        emit(state.copyWith(corners: next));
      } else {
        _dragRectCorner(corner, p);
      }
    } else if (edge != null) {
      _dragRectEdge(edge, p);
    }
  }

  void _dragRectCorner(int index, Offset p) {
    final Offset opposite = state.corners[(index + 2) % 4];
    final double dx = _keepApart(p.dx, opposite.dx);
    final double dy = _keepApart(p.dy, opposite.dy);
    final bool left = dx < opposite.dx;
    final bool top = dy > opposite.dy;
    // the dragged corner may cross over the opposite one
    _cornerDrag = left ? (top ? 0 : 3) : (top ? 1 : 2);
    emit(state.copyWith(corners: _rect(dx, dy, opposite.dx, opposite.dy)));
  }

  /// Sides: 0 top, 1 right, 2 bottom, 3 left. Moves only that side.
  void _dragRectEdge(int edge, Offset p) {
    final List<Offset> c = state.corners;
    final double minX = c[0].dx, maxX = c[1].dx, maxY = c[0].dy, minY = c[2].dy;
    switch (edge) {
      case 0:
        emit(state.copyWith(
          corners: _rect(minX, _atLeast(p.dy, minY + _minSide), maxX, minY),
        ));
      case 1:
        emit(state.copyWith(
          corners: _rect(minX, maxY, _atLeast(p.dx, minX + _minSide), minY),
        ));
      case 2:
        emit(state.copyWith(
          corners: _rect(minX, maxY, maxX, _atMost(p.dy, maxY - _minSide)),
        ));
      case 3:
        emit(state.copyWith(
          corners: _rect(_atMost(p.dx, maxX - _minSide), maxY, maxX, minY),
        ));
    }
  }

  /// Double-tap on a corner of a polygon removes it (3 corners stay).
  void removeCorner(Offset point, double radius) {
    if (!state.polygonMode || state.corners.length <= 3) return;
    for (int i = 0; i < state.corners.length; i++) {
      if ((state.corners[i] - point).distance <= radius) {
        emit(state.copyWith(corners: [...state.corners]..removeAt(i)));
        return;
      }
    }
  }

  // ----- geometry helpers -----

  /// Middle of the side that starts at corner [i].
  Offset midpoint(int i) {
    final List<Offset> c = state.corners;
    return (c[i] + c[(i + 1) % c.length]) / 2;
  }

  double _round(double v) => (v / _snap).round() * _snap;

  double _keepApart(double v, double from) {
    if ((v - from).abs() >= _minSide) return v;
    return v < from ? from - _minSide : from + _minSide;
  }

  double _atLeast(double v, double min) => v < min ? min : v;
  double _atMost(double v, double max) => v > max ? max : v;

  Rect _boundsOf(List<Offset> c) {
    double minX = c.first.dx, maxX = minX, minY = c.first.dy, maxY = minY;
    for (final Offset o in c) {
      if (o.dx < minX) minX = o.dx;
      if (o.dx > maxX) maxX = o.dx;
      if (o.dy < minY) minY = o.dy;
      if (o.dy > maxY) maxY = o.dy;
    }
    return Rect.fromLTRB(minX, minY, maxX, maxY);
  }

  List<Offset> _boundingBox(List<Offset> c) {
    final Rect r = _boundsOf(c);
    return _rect(r.left, r.bottom, r.right, r.top);
  }

  /// Rectangle corners from any two opposite corners.
  List<Offset> _rect(double x1, double y1, double x2, double y2) {
    final double left = x1 < x2 ? x1 : x2;
    final double right = x1 < x2 ? x2 : x1;
    final double top = y1 > y2 ? y1 : y2;
    final double bottom = y1 > y2 ? y2 : y1;
    return [
      Offset(left, top),
      Offset(right, top),
      Offset(right, bottom),
      Offset(left, bottom),
    ];
  }

  @override
  Future<void> close() {
    _robot.dispose();
    return super.close();
  }
}
