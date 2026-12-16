import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:moni_on_robot_display/deviation and viewing/cubits/model_3d_state.dart';

/// What is selected on the 3D model screen.
class Model3dCubit extends Cubit<Model3dState> {
  Model3dCubit() : super(const Model3dState());

  void showView(ModelView view) => emit(state.copyWith(view: view));

  void selectTool(ModelTool tool) => emit(state.copyWith(tool: tool));

  void selectNav(int index) => emit(state.copyWith(navIndex: index));
}
