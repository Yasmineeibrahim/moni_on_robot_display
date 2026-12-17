import 'package:flutter/material.dart';
import 'package:moni_on_robot_display/custom widgets/cards/deviation_card.dart';
import 'package:moni_on_robot_display/custom widgets/no_model_badge/widget/no_model_badge.dart';

class DeviationUpload extends StatelessWidget {
  final bool has2dModel;
  final bool has3dModel;

  const DeviationUpload({
    super.key,
    this.has2dModel = false,
    this.has3dModel = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _withBadge(
          const DeviationCard(
            iconAsset: 'lib/assets/deviation/cad-upload-icon_image-53@2x.png',
            iconWidth: 310,
            iconShift: Offset(-17, -15),
            title: '2D DEVIATION',
            description: 'Upload Your 2D Drawings In\nDWG, DXF, PDF, PNG',
            colors: [Color(0xFFFFD9D9), Color(0xFFFFFAFA)],
          ),
          has2dModel ? null : 'No 2D model uploaded',
        ),
        const SizedBox(height: 96),
        _withBadge(
          const DeviationCard(
            iconAsset: 'lib/assets/deviation/3d-model-scan-icon_image-54@2x.png',
            iconWidth: 290,
            iconShift: Offset(16, -5),
            title: '3D DEVIATION',
            description: 'Upload Your 3D Models In IFC,\nRVT, OBJ, FBX, Or STL',
            colors: [Color(0xFFFFF7F7), Color(0xFFFFB8B8)],
          ),
          has3dModel ? null : 'No 3D model uploaded',
        ),
      ],
    );
  }

  Widget _withBadge(Widget card, String? missing) {
    if (missing == null) return card;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        card,
        Positioned(
          top: -30,
          right: 32,
          child: NoModelBadge(text: missing),
        ),
      ],
    );
  }
}
