import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:moni_on_robot_display/models/floor_plan.dart';
import 'package:moni_on_robot_display/models/map_info.dart';
import 'package:moni_on_robot_display/models/scan_output.dart';
import 'package:moni_on_robot_display/scanning/services/robot_service.dart';

class ScanOutputService {
  final RobotService _robot;

  ScanOutputService(this._robot);

  Future<ScanOutput?> load({bool fromScan = false, String? session}) async {
    final Uint8List? png = await _robot.fetchMapPng();
    if (png == null) return null;
    final Map<String, dynamic>? state = await _robot.fetchState();
    final MapInfo? info = MapInfo.fromJson(state?['map']);
    final double resolution = info?.resolution ?? 0.05;

    final ui.Codec codec = await ui.instantiateImageCodec(png);
    final ui.Image image = (await codec.getNextFrame()).image;
    final ByteData? data =
        await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    if (data == null) return null;
    final Uint8List pixels = data.buffer.asUint8List();

    final int width = image.width;
    final int height = image.height;
    int minX = width, minY = height, maxX = -1, maxY = -1;
    final Uint8List grid = Uint8List(width * height);
    for (int y = 0; y < height; y++) {
      for (int x = 0; x < width; x++) {
        final int r = pixels[(y * width + x) * 4];
        final int g = pixels[(y * width + x) * 4 + 1];
        final int b = pixels[(y * width + x) * 4 + 2];
        final bool grey = (r - g).abs() < 12 && (g - b).abs() < 12;
        int kind = 0;
        if (r >= 240 && grey) {
          kind = 1;
        } else if (r <= 60) {
          kind = 2;
        }
        grid[y * width + x] = kind;
        if (kind != 0) {
          minX = math.min(minX, x);
          minY = math.min(minY, y);
          maxX = math.max(maxX, x);
          maxY = math.max(maxY, y);
        }
      }
    }
    if (maxX < 0) return null;

    const int pad = 2;
    final int x0 = math.max(0, minX - pad);
    final int y0 = math.max(0, minY - pad);
    final int x1 = math.min(width - 1, maxX + pad);
    final int y1 = math.min(height - 1, maxY + pad);
    final int cols = x1 - x0 + 1;
    final int rows = y1 - y0 + 1;
    final Uint8List cells = Uint8List(cols * rows);

    int free = 0;
    int walls = 0;
    int fMinX = cols, fMinY = rows, fMaxX = -1, fMaxY = -1;
    for (int y = 0; y < rows; y++) {
      for (int x = 0; x < cols; x++) {
        final int kind = grid[(y + y0) * width + x + x0];
        cells[y * cols + x] = kind;
        if (kind == 1) {
          free++;
          fMinX = math.min(fMinX, x);
          fMinY = math.min(fMinY, y);
          fMaxX = math.max(fMaxX, x);
          fMaxY = math.max(fMaxY, y);
        } else if (kind == 2) {
          walls++;
        }
      }
    }
    if (fMaxX < 0) return null;

    final ui.Image smooth = await _smooth(cells, cols, rows);
    final Map<String, dynamic>? scan = fromScan && session == null
        ? null
        : await _robot.fetchScan(name: session);
    final Object? area = scan?['area_m2'];
    final Object? pictures = scan?['pictures'] ?? scan?['n'];
    final Object? name = scan?['name'];

    final String? scanName = name is String ? name : null;
    final ScanOutput output = ScanOutput(
      smooth: smooth,
      cells: cells,
      cols: cols,
      rows: rows,
      freeBounds: ui.Rect.fromLTRB(
        fMinX.toDouble(),
        fMinY.toDouble(),
        (fMaxX + 1).toDouble(),
        (fMaxY + 1).toDouble(),
      ),
      resolution: resolution,
      widthM: (fMaxX - fMinX + 1) * resolution,
      depthM: (fMaxY - fMinY + 1) * resolution,
      areaM2: area is num ? area.toDouble() : free * resolution * resolution,
      wallLengthM: walls * resolution,
      pictures: pictures is num ? pictures.round() : 0,
      scanName: scanName,
    );
    return refreshExtras(output);
  }

  Future<ScanOutput> refreshExtras(ScanOutput output) async {
    final String? name = output.scanName;
    if (name == null) return output;
    final String base = '/scans/${Uri.encodeComponent(name)}';
    final Map<String, dynamic>? scan = await _robot.fetchScan(name: name);
    final Object? rawResults = scan?['results'];
    final Set<String> results = rawResults is List
        ? {for (final Object? r in rawResults) if (r is String) r}
        : output.results;
    final bool listed = rawResults is List;

    FloorPlan? plan = output.plan;
    if (plan == null && (!listed || results.contains('floorplan.json'))) {
      plan = FloorPlan.fromJson(await _robot.fetchJson('$base/floorplan.json'));
    }
    String? modelUrl = output.modelUrl;
    if (modelUrl == null) {
      final bool ready = listed
          ? results.contains('model.glb')
          : await _robot.exists('$base/model.glb');
      if (ready) modelUrl = '${_robot.baseUrl}$base/model.glb';
    }
    return output.withExtras(plan: plan, modelUrl: modelUrl, results: results);
  }

  Future<ui.Image> _smooth(Uint8List cells, int cols, int rows) async {
    const int s = ScanOutput.smoothScale;
    final int w = cols * s;
    final int h = rows * s;
    Float32List field(bool Function(int kind) test) {
      final Float32List out = Float32List(w * h);
      for (int y = 0; y < h; y++) {
        final double sy = (y + 0.5) / s - 0.5;
        final int y0 = sy.floor();
        final double fy = sy - y0;
        for (int x = 0; x < w; x++) {
          final double sx = (x + 0.5) / s - 0.5;
          final int x0 = sx.floor();
          final double fx = sx - x0;
          double at(int cx, int cy) {
            if (cx < 0 || cy < 0 || cx >= cols || cy >= rows) return 0;
            return test(cells[cy * cols + cx]) ? 1 : 0;
          }

          final double top = at(x0, y0) * (1 - fx) + at(x0 + 1, y0) * fx;
          final double bottom =
              at(x0, y0 + 1) * (1 - fx) + at(x0 + 1, y0 + 1) * fx;
          out[y * w + x] = top * (1 - fy) + bottom * fy;
        }
      }
      return _blur(out, w, h, 3);
    }

    final Float32List known = field((k) => k != 0);
    final Float32List wall = field((k) => k == 2);

    double ramp(double v) {
      final double t = ((v - 0.35) / 0.3).clamp(0.0, 1.0);
      return t * t * (3 - 2 * t);
    }

    final Uint8List rgba = Uint8List(w * h * 4);
    for (int i = 0; i < w * h; i++) {
      final double floorA = ramp(known[i]);
      final double wallA = ramp(wall[i]);
      rgba[i * 4] = (236 + (31 - 236) * wallA).round();
      rgba[i * 4 + 1] = (239 + (41 - 239) * wallA).round();
      rgba[i * 4 + 2] = (244 + (55 - 244) * wallA).round();
      rgba[i * 4 + 3] = (math.max(floorA, wallA) * 255).round();
    }

    final Completer<ui.Image> done = Completer<ui.Image>();
    ui.decodeImageFromPixels(
        rgba, w, h, ui.PixelFormat.rgba8888, done.complete);
    return done.future;
  }

  Float32List _blur(Float32List src, int w, int h, int radius) {
    final Float32List tmp = Float32List(w * h);
    final Float32List out = Float32List(w * h);
    final double norm = 1 / (radius * 2 + 1);
    for (int y = 0; y < h; y++) {
      double sum = 0;
      for (int x = -radius; x <= radius; x++) {
        sum += src[y * w + x.clamp(0, w - 1)];
      }
      for (int x = 0; x < w; x++) {
        tmp[y * w + x] = sum * norm;
        sum += src[y * w + (x + radius + 1).clamp(0, w - 1)] -
            src[y * w + (x - radius).clamp(0, w - 1)];
      }
    }
    for (int x = 0; x < w; x++) {
      double sum = 0;
      for (int y = -radius; y <= radius; y++) {
        sum += tmp[y.clamp(0, h - 1) * w + x];
      }
      for (int y = 0; y < h; y++) {
        out[y * w + x] = sum * norm;
        sum += tmp[(y + radius + 1).clamp(0, h - 1) * w + x] -
            tmp[(y - radius).clamp(0, h - 1) * w + x];
      }
    }
    return out;
  }
}
