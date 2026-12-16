import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:moni_on_robot_display/custom widgets/area/zoom_buttons.dart';
import 'package:moni_on_robot_display/models/area_viewport.dart';
import 'package:moni_on_robot_display/painters/area_shape_painter.dart';
import 'package:moni_on_robot_display/painters/robot_top_painter.dart';
import 'package:moni_on_robot_display/painters/ruler_grid_painter.dart';
import 'package:moni_on_robot_display/scanning/cubits/area_select_cubit.dart';
import 'package:moni_on_robot_display/scanning/cubits/area_select_state.dart';

/// The robot in the middle of a metric grid with rulers. Drag a corner or
/// the middle of a side to change the area; pinch (or use the buttons) to
/// zoom, which changes the scale of the rulers.
class AreaEditor extends StatelessWidget {
  /// How close a finger must be to a handle to pick it up, in pixels.
  static const double _grabPixels = 34;

  const AreaEditor({super.key});

  @override
  Widget build(BuildContext context) {
    final AreaSelectCubit cubit = context.read<AreaSelectCubit>();

    return BlocBuilder<AreaSelectCubit, AreaSelectState>(
      builder: (context, state) => LayoutBuilder(
        builder: (context, box) {
          final AreaViewport view = AreaViewport(
            size: box.biggest,
            scale: state.scale,
          );
          final double grab = _grabPixels / state.scale;
          Offset doubleTapAt = Offset.zero;

          return ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: Stack(
              fit: StackFit.expand,
              children: [
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onScaleStart: (d) {
                    cubit.pinchStart();
                    cubit.release();
                    if (d.pointerCount == 1) {
                      cubit.grab(view.toMetres(d.localFocalPoint), grab);
                    }
                  },
                  onScaleUpdate: (d) {
                    if (d.pointerCount >= 2) {
                      cubit.release();
                      cubit.pinchUpdate(d.scale);
                    } else if (cubit.isDragging) {
                      cubit.dragTo(view.toMetres(d.localFocalPoint));
                    }
                  },
                  onScaleEnd: (_) => cubit.release(),
                  onDoubleTapDown: (d) => doubleTapAt = d.localPosition,
                  onDoubleTap: () =>
                      cubit.removeCorner(view.toMetres(doubleTapAt), grab),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      const ColoredBox(color: Color(0xFFF8F6F6)),
                      CustomPaint(painter: RulerGridPainter(view: view)),
                      CustomPaint(
                        painter: RobotTopPainter(
                          view: view,
                          yaw: state.robot == null ? null : state.yaw,
                        ),
                      ),
                      CustomPaint(
                        painter: AreaShapePainter(
                          view: view,
                          corners: state.corners,
                        ),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  top: 14,
                  right: 14,
                  child: ZoomButtons(
                    onZoomIn: () => cubit.zoomBy(1.25),
                    onZoomOut: () => cubit.zoomBy(0.8),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
