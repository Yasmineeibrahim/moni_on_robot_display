import 'package:flutter/animation.dart';

class RecordButtonState {
  final double progress;

  final double maxScale;

  final bool enabled;

  const RecordButtonState({
    this.progress = 0,
    this.maxScale = 20,
    this.enabled = true,
  });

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
