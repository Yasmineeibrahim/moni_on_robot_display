import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:moni_on_robot_display/models/map_picture.dart';

/// The robot's map picture paints cells it has not seen yet in grey. This
/// makes those cells transparent so only the mapped area is drawn, and counts
/// the floor and wall cells.
///
/// Walls (dark) and free space (light) are kept; anything in between is
/// treated as "unknown". Returns the original bytes if decoding fails.
Future<MapPicture> readMapPicture(Uint8List png) async {
  try {
    final ui.Codec codec = await ui.instantiateImageCodec(png);
    final ui.Image image = (await codec.getNextFrame()).image;
    final ByteData? data =
        await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    if (data == null) return MapPicture(png);

    final Uint8List pixels = data.buffer.asUint8List();
    int free = 0;
    int walls = 0;
    for (int i = 0; i < pixels.length; i += 4) {
      final int r = pixels[i];
      final int g = pixels[i + 1];
      final int b = pixels[i + 2];
      final bool grey = (r - g).abs() < 12 && (g - b).abs() < 12;
      if (grey && r > 60 && r < 240) {
        pixels[i + 3] = 0;
      } else if (r >= 240) {
        free++;
      } else if (r <= 60) {
        walls++;
      }
    }

    final ui.ImmutableBuffer buffer =
        await ui.ImmutableBuffer.fromUint8List(pixels);
    final ui.ImageDescriptor descriptor = ui.ImageDescriptor.raw(
      buffer,
      width: image.width,
      height: image.height,
      pixelFormat: ui.PixelFormat.rgba8888,
    );
    final ui.Image cleaned =
        (await (await descriptor.instantiateCodec()).getNextFrame()).image;
    final ByteData? out = await cleaned.toByteData(
      format: ui.ImageByteFormat.png,
    );
    return MapPicture(
      out == null ? png : out.buffer.asUint8List(),
      freeCells: free,
      wallCells: walls,
    );
  } catch (_) {
    return MapPicture(png);
  }
}
