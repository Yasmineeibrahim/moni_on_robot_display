import 'dart:math';

import 'package:flutter/animation.dart';

/// Two clocks drive the tag: [intro] plays once (beam, bubble, ID decoding),
/// then [loop] repeats the scan and pulse.
class RobotIdTagState {
  static const String decodeChars = '0123456789ABCDEFHKMNPRSTUVWXYZ';

  /// Progress of the intro, 0..1.
  final double intro;

  /// Progress of the repeating loop, 0..1 (only runs once the intro is done).
  final double loop;

  /// True once the intro is finished.
  final bool looping;

  const RobotIdTagState({
    this.intro = 0,
    this.loop = 0,
    this.looping = false,
  });

  static double phase(double t, double start, double end,
      [Curve curve = Curves.easeInOut]) {
    return curve.transform(((t - start) / (end - start)).clamp(0.0, 1.0));
  }

  static double bump(double t, double start, double end) {
    if (t <= start || t >= end) return 0;
    return sin((t - start) / (end - start) * pi);
  }

  /// Position of the scan line over the label, or null when it is not running.
  double? get scan {
    if (!looping) return intro < 0.35 ? phase(intro, 0, 0.35) : null;
    return loop < 0.4 ? phase(loop, 0, 0.4) : null;
  }

  /// Position of the light pulse travelling along the beam, or null.
  double? get pulse =>
      looping && loop > 0.3 && loop < 0.85 ? phase(loop, 0.3, 0.85) : null;

  /// Extra glow around the ID bubble.
  double get flash => looping ? bump(loop, 0.7, 1) : bump(intro, 0.6, 1);

  double get beam => phase(intro, 0.2, 0.55);

  double get labelGlow {
    final double? s = scan;
    return phase(intro, 0, 0.3) * (0.6 + 0.4 * (s == null ? 0 : sin(s * pi)));
  }

  double get bubbleOpacity => phase(intro, 0.45, 0.6);

  double get bubbleScale =>
      0.8 + 0.2 * phase(intro, 0.45, 0.7, Curves.easeOutBack);

  /// Character [index] of [id] while it "decodes": random until it settles.
  String idChar(String id, int index) {
    final double settleAt = 0.72 + 0.06 * index;
    if (intro >= settleAt) return id[index];
    final int frame = (intro * 60).floor();
    return decodeChars[Random(frame * 31 + index).nextInt(decodeChars.length)];
  }
}
