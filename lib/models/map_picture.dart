import 'dart:typed_data';

/// The robot's map picture, with what it shows counted up.
class MapPicture {
  /// PNG bytes, with the unexplored cells transparent.
  final Uint8List png;

  /// Map cells seen as open floor, and as walls or obstacles. Both are 0 when
  /// the picture could not be read.
  final int freeCells;
  final int wallCells;

  const MapPicture(this.png, {this.freeCells = 0, this.wallCells = 0});
}
