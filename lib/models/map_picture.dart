import 'dart:typed_data';

class MapPicture {
  final Uint8List png;

  final int freeCells;
  final int wallCells;

  const MapPicture(this.png, {this.freeCells = 0, this.wallCells = 0});
}
