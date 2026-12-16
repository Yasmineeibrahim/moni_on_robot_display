import 'package:flutter/material.dart';

class FadingImage extends StatelessWidget {
  final String asset;
  final double height;
  final Color fadeColor;

  const FadingImage({
    super.key,
    required this.asset,
    this.height = 600,
    this.fadeColor = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: height,
      decoration: BoxDecoration(
        image: DecorationImage(image: AssetImage(asset), fit: BoxFit.fitWidth),
      ),
      foregroundDecoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            fadeColor,
            fadeColor.withValues(alpha: 0),
            fadeColor.withValues(alpha: 0),
            fadeColor,
          ],
          stops: const [0.0, 0.25, 0.7, 1.0],
        ),
      ),
    );
  }
}
