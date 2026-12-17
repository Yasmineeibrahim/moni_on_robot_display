import 'package:flutter/material.dart';
import 'package:moni_on_robot_display/models/scan_output.dart';
import 'package:moni_on_robot_display/painters/iso_model_painter.dart';
import 'package:moni_on_robot_display/painters/plan_iso_painter.dart';
import 'package:moni_on_robot_display/painters/plan_map_painter.dart';
import 'package:moni_on_robot_display/painters/scan_map_painter.dart';

class ScanModelView extends StatelessWidget {
  final ScanOutput output;
  final bool threeD;
  final bool showDimensions;

  const ScanModelView({
    super.key,
    required this.output,
    required this.threeD,
    required this.showDimensions,
  });

  @override
  Widget build(BuildContext context) {
    return InteractiveViewer(
      maxScale: 4,
      child: SizedBox.expand(
        child: CustomPaint(
          painter: _painter(),
        ),
      ),
    );
  }

  CustomPainter _painter() {
    final plan = output.plan;
    if (plan != null) {
      return threeD
          ? PlanIsoPainter(plan)
          : PlanMapPainter(plan, showDimensions: showDimensions);
    }
    return threeD
        ? IsoModelPainter(output)
        : ScanMapPainter(output, showDimensions: showDimensions);
  }
}
