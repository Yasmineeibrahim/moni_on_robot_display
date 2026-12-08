import 'package:flutter/animation.dart';

class RecordButtonState {
  /// How far the button has been held, 0..1.
  final double progress;

  /// Scale the inner dot needs to cover the screen from the button centre.
  final double maxScale;

  final bool enabled;

  const RecordButtonState({
    this.progress = 0,
    this.maxScale = 20,
    this.enabled = true,
  });

  /// Current scale of the red dot.
  double get scale => 1 + (maxScale - 1) * Curves.easeIn.transform(progress);

  RecordButtonState copyWith({
    double? progress,
    double? maxScale,
    bool? enabled,
  }) {
    return RecordButtonState(
      progress: progress ?? this.progress,
      maxScale: maxScale ?? this.maxScale,
      enabled: enabled ?? this.enabled,
    );
  }
}
