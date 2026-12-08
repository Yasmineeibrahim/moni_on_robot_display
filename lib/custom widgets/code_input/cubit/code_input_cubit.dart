import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:moni_on_robot_display/custom widgets/code_input/cubit/code_input_state.dart';

/// Holds the digits typed so far into the code boxes.
class CodeInputCubit extends Cubit<CodeInputState> {
  final int length;

  /// The hidden text field's controller (so it can start filled in).
  final TextEditingController controller;

  CodeInputCubit(this.length, {String initialText = ''})
      : controller = TextEditingController(text: initialText),
        super(CodeInputState(text: initialText, length: length));

  void changed(String text) => emit(CodeInputState(text: text, length: length));

  @override
  Future<void> close() {
    controller.dispose();
    return super.close();
  }
}
