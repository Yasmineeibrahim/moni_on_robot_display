import 'package:flutter/material.dart';
import 'package:model_viewer_plus/model_viewer_plus.dart';

class GlbViewer extends StatelessWidget {
  final String path;

  const GlbViewer({super.key, required this.path});

  @override
  Widget build(BuildContext context) {
    return ModelViewer(
      key: ValueKey(path),
      src: Uri.file(path).toString(),
      alt: 'Scanned 3D model',
      cameraControls: true,
      autoRotate: false,
      orientation: '0deg -90deg 0deg',
      backgroundColor: Colors.transparent,
      disableTap: true,
    );
  }
}
