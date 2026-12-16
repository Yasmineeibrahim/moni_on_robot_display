import 'package:flutter/material.dart';
import 'package:moni_on_robot_display/custom widgets/cards/deviation_card.dart';

class DeviationUpload extends StatelessWidget {
  const DeviationUpload({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        DeviationCard(
          iconAsset: 'lib/assets/deviation/cad-upload-icon_image-53@2x.png',
          iconWidth: 310,
          iconShift: Offset(-17, -15),
          title: '2D DEVIATION',
          description: 'Upload Your 2D Drawings In\nDWG, DXF, PDF, PNG',
          colors: [Color(0xFFFFD9D9), Color(0xFFFFFAFA)],
        ),
        SizedBox(height: 96),
        DeviationCard(
          iconAsset: 'lib/assets/deviation/3d-model-scan-icon_image-54@2x.png',
          iconWidth: 290,
          iconShift: Offset(16, -5),
          title: '3D DEVIATION',
          description: 'Upload Your 3D Models In IFC,\nRVT, OBJ, FBX, Or STL',
          colors: [Color(0xFFFFF7F7), Color(0xFFFFB8B8)],
        ),
      ],
    );
  }
}
