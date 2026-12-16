import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:moni_on_robot_display/deviation and viewing/cubits/home_state.dart';

/// What is selected on the home screen.
class HomeCubit extends Cubit<HomeState> {
  HomeCubit() : super(const HomeState());

  void showView(ModelView view) => emit(state.copyWith(view: view));

  void selectTool(ModelTool tool) => emit(state.copyWith(tool: tool));

  void selectNav(int index) => emit(state.copyWith(navIndex: index));
}
