import 'package:flutter/animation.dart';

class TopBarState {
  static const int chipCount = 4;

  final double value;

  final bool closing;

  const TopBarState({this.value = 0, this.closing = false});

  bool get open => value > 0;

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
