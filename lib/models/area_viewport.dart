import 'dart:ui';

class AreaViewport {
  static const double rulerX = 92;
  static const double rulerBottom = 84;

  final Size size;
  final double scale;

  const AreaViewport({required this.size, required this.scale});

  double get verticalRulerX => rulerX;
  double get horizontalRulerY => size.height - rulerBottom;

  Offset get origin => Offset(
        (verticalRulerX + size.width) / 2,
        horizontalRulerY / 2,
      );

  Offset toPixel(Offset metres) => Offset(
        origin.dx + metres.dx * scale,
        origin.dy - metres.dy * scale,
      );

  Offset toMetres(Offset pixel) => Offset(
        (pixel.dx - origin.dx) / scale,
        -(pixel.dy - origin.dy) / scale,
      );
}
