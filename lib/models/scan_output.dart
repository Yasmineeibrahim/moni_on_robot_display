import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:moni_on_robot_display/models/floor_plan.dart';

class ScanOutput {
  static const int smoothScale = 4;

  final ui.Image smooth;
  final Uint8List cells;
  final int cols;
  final int rows;
  final ui.Rect freeBounds;
  final double resolution;
  final double widthM;
  final double depthM;
  final double areaM2;
  final double wallLengthM;
  final int pictures;
  final String? scanName;
  final FloorPlan? plan;
  final String? modelUrl;
  final Set<String> results;

  const ScanOutput({
    required this.smooth,
    required this.cells,
    required this.cols,
    required this.rows,
    required this.freeBounds,
    required this.resolution,
    required this.widthM,
    required this.depthM,
    required this.areaM2,
    required this.wallLengthM,
    this.pictures = 0,
    this.scanName,
    this.plan,
    this.modelUrl,
    this.results = const {},
  });

  ScanOutput withExtras({
    FloorPlan? plan,
    String? modelUrl,
    Set<String>? results,
  }) =>
      ScanOutput(
        smooth: smooth,
        cells: cells,
        cols: cols,
        rows: rows,
        freeBounds: freeBounds,
        resolution: resolution,
        widthM: plan?.bounds.width ?? widthM,
        depthM: plan?.bounds.height ?? depthM,
        areaM2: plan != null && plan.areaM2 > 0 ? plan.areaM2 : areaM2,
        wallLengthM: plan?.wallLengthM ?? wallLengthM,
        pictures: pictures,
        scanName: scanName,
        plan: plan ?? this.plan,
        modelUrl: modelUrl ?? this.modelUrl,
        results: results ?? this.results,
      );
}
