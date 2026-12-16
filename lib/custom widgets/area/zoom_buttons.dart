import 'package:flutter/material.dart';
import 'package:moni_on_robot_display/custom widgets/buttons/round_icon_button.dart';

/// A small "+" and "-" pair for zooming.
class ZoomButtons extends StatelessWidget {
  final VoidCallback onZoomIn;
  final VoidCallback onZoomOut;

  const ZoomButtons({
    super.key,
    required this.onZoomIn,
    required this.onZoomOut,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        RoundIconButton(icon: Icons.add, onTap: onZoomIn),
        const SizedBox(height: 10),
        RoundIconButton(icon: Icons.remove, onTap: onZoomOut),
      ],
    );
  }
}
