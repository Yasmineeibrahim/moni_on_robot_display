import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';


abstract class AnimatedCubit<S> extends Cubit<S> implements TickerProvider {
  final List<AnimationController> _controllers = [];

  AnimatedCubit(super.initialState);

  @override
  Ticker createTicker(TickerCallback onTick) => Ticker(onTick);

 @protected
  AnimationController createController(Duration duration) {
    final AnimationController controller =
        AnimationController(vsync: this, duration: duration);
    _controllers.add(controller);
    return controller;
  }

  @override
  Future<void> close() {
    for (final AnimationController controller in _controllers) {
      controller.dispose();
    }
    return super.close();
  }
}
