import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// A cubit that can own [AnimationController]s, so animated widgets can stay
/// stateless: the cubit is the [TickerProvider] and the widget just rebuilds
/// from the emitted state.
abstract class AnimatedCubit<S> extends Cubit<S> implements TickerProvider {
  final List<AnimationController> _controllers = [];

  AnimatedCubit(super.initialState);

  @override
  Ticker createTicker(TickerCallback onTick) => Ticker(onTick);

  /// Creates a controller that is disposed together with the cubit.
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
