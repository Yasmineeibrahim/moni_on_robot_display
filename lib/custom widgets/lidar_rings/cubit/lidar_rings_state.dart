import 'package:flutter/animation.dart';

/// Size and opacity of one expanding ring.
class LidarRing {
  final double width;
  final double height;
  final double centerY;
  final double opacity;

  const LidarRing({
    required this.width,
    required this.height,
    required this.centerY,
    required this.opacity,
  });
}

class LidarRingsState {
  static const double boxWidth = 400;
  static const double boxHeight = 260;
  static const int ringCount = 3;

  final List<LidarRing> rings;

  const LidarRingsState(this.rings);

  /// The rings are spread evenly over the loop; each one grows, rises and
  /// fades in then out.
  factory LidarRingsState.at(double progress) {
    return LidarRingsState([
      for (int i = 0; i < ringCount; i++)
        () {
          final double t = (progress + i / ringCount) % 1;
          final double width = boxWidth - 220 * t;
          final double fadeIn =
              Curves.easeInOut.transform((t / 0.12).clamp(0, 1));
          final double fadeOut =
              Curves.easeInOut.transform(((1 - t) / 0.88).clamp(0, 1));
          return LidarRing(
            width: width,
            height: width * 0.25,
            centerY: 275 - 195 * t,
            opacity: fadeIn * fadeOut,
          );
        }(),
    ]);
  }
}
