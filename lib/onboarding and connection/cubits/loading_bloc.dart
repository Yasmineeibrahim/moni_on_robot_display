import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:moni_on_robot_display/onboarding and connection/cubits/loading_event.dart';
import 'package:moni_on_robot_display/onboarding and connection/cubits/loading_state.dart';

/// Pretends to connect to the robot, then reports that it is done.
class LoadingBloc extends Bloc<LoadingEvent, LoadingState> {
  LoadingBloc() : super(LoadingState.loading) {
    on<LoadingStarted>((event, emit) async {
      await Future.delayed(const Duration(seconds: 4));
      emit(LoadingState.done);
    });
  }
}
