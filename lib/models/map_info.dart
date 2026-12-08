import 'dart:ui';

/// Where the robot's map image sits in the world (from `/state` -> `map`).
class MapInfo {
  /// Changes whenever the robot has a new map picture.
  final int seq;

  /// Size of the map picture in pixels.
  final int width;
  final int height;

  /// Metres per pixel.
  final double resolution;

  /// World position (metres) of the bottom-left corner of the picture.
  final double originX;
  final double originY;

  const MapInfo({
    required this.seq,
    required this.width,
    required this.height,
    required this.resolution,
    required this.originX,
    required this.originY,
  });

  /// Reads the `map` object of `/state`. Returns null when it is missing or
  /// incomplete (no map yet).
  static MapInfo? fromJson(Object? json) {
    if (json is! Map) return null;
    double? number(String key) {
      final Object? value = json[key];
      return value is num ? value.toDouble() : null;
    }

    final double? w = number('w');
    final double? h = number('h');
    final double? res = number('res');
    if (w == null || h == null || res == null || res <= 0 || w <= 0 || h <= 0) {
      return null;
    }
    return MapInfo(
      seq: number('seq')?.round() ?? 0,
      width: w.round(),
      height: h.round(),
      resolution: res,
      originX: number('ox') ?? 0,
      originY: number('oy') ?? 0,
    );
  }

  /// World metres -> map picture pixels (y goes down in the picture).
  Offset worldToPixel(double x, double y) => Offset(
        (x - originX) / resolution,
        height - (y - originY) / resolution,
      );

  /// Map picture pixels -> world metres.
  Offset pixelToWorld(Offset pixel) => Offset(
        pixel.dx * resolution + originX,
        (height - pixel.dy) * resolution + originY,
      );
}
