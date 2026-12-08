import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:moni_on_robot_display/custom widgets/code_input/cubit/code_input_state.dart';

/// Holds the digits typed so far into the code boxes.
class CodeInputCubit extends Cubit<CodeInputState> {
  final int length;

  CodeInputCubit(this.length) : super(CodeInputState(length: length));

  void changed(String text) => emit(CodeInputState(text: text, length: length));
}
