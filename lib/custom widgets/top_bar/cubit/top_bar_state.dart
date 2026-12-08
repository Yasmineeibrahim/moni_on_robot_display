import 'package:flutter/animation.dart';

class TopBarState {
  static const int chipCount = 4;

  /// How far the menu has slid open, 0..1.
  final double value;

  /// True while the menu is closing (it uses a different curve then).
  final bool closing;

  const TopBarState({this.value = 0, this.closing = false});

  bool get open => value > 0;

  /// Slide progress of chip [index]: they come out one after another and
  /// go back in the opposite order. Can overshoot 1 for the bounce.
  double chipProgress(int index) {
    final Interval opening = Interval(
      index * 0.15,
      0.55 + index * 0.15,
      curve: Curves.easeOutBack,
    );
    final int back = chipCount - 1 - index;
    final Interval closingCurve = Interval(
      back * 0.15,
      0.55 + back * 0.15,
      curve: Curves.easeInCubic,
    );
    return (closing ? closingCurve : opening).transform(value);
  }
}
