import 'dart:ui';

/// Maps between metres around the robot (x right, y up, robot at 0,0) and
/// pixels of the area editor. [scale] is pixels per metre (the zoom).
class AreaViewport {
  /// Space kept for the rulers on the left and at the bottom.
  static const double rulerX = 92;
  static const double rulerBottom = 84;

  final Size size;
  final double scale;

  const AreaViewport({required this.size, required this.scale});

  /// Pixel position of the vertical ruler line and horizontal ruler line.
  double get verticalRulerX => rulerX;
  double get horizontalRulerY => size.height - rulerBottom;

  /// Where the robot (0, 0 metres) is drawn: centre of the free space.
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
