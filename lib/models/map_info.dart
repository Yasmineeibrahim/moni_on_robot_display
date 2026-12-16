import 'dart:ui';

class MapInfo {
  final int seq;

  final int width;
  final int height;

  final double resolution;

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

  Offset worldToPixel(double x, double y) => Offset(
        (x - originX) / resolution,
        height - (y - originY) / resolution,
      );

  Offset pixelToWorld(Offset pixel) => Offset(
        pixel.dx * resolution + originX,
        (height - pixel.dy) * resolution + originY,
      );
}
