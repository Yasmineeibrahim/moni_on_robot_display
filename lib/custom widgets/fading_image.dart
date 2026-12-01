import 'package:flutter/material.dart';

/// Image that fades into white at the top and bottom.
class FadingImage extends StatelessWidget {
  final String asset;

  const FadingImage({super.key, required this.asset});

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      blendMode: BlendMode.dstIn,
      shaderCallback: (rect) => const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0x00FFFFFF),
          Color(0xFFFFFFFF),
          Color(0xFFFFFFFF),
          Color(0x00FFFFFF),
        ],
        stops: [0.0, 0.25, 0.7, 1.0],
      ).createShader(rect),
      child: Image.asset(asset, fit: BoxFit.fitWidth),
    );
  }
}
