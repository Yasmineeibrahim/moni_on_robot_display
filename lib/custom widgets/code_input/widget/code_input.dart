import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:moni_on_robot_display/app_colors.dart';
import 'package:moni_on_robot_display/custom widgets/code_input/cubit/code_input_cubit.dart';
import 'package:moni_on_robot_display/custom widgets/code_input/cubit/code_input_state.dart';

class CodeInput extends StatelessWidget {
  final int length;
  final double width;
  final double height;
  final ValueChanged<String>? onChanged;

  /// Digits to show already filled in.
  final String initialText;

  const CodeInput({
    super.key,
    this.length = 5,
    this.width = 489,
    this.height = 86,
    this.onChanged,
    this.initialText = '',
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => CodeInputCubit(length, initialText: initialText),
      child: Builder(
        builder: (context) => SizedBox(
          width: width,
          height: height,
          child: Stack(
            children: [
              Positioned.fill(
                child: Opacity(
                  opacity: 0,
                  child: TextField(
                    controller: context.read<CodeInputCubit>().controller,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(length),
                    ],
                    showCursor: false,
                    enableInteractiveSelection: false,
                    decoration: const InputDecoration(border: InputBorder.none),
                    onChanged: (text) {
                      context.read<CodeInputCubit>().changed(text);
                      onChanged?.call(text);
                    },
                  ),
                ),
              ),
              IgnorePointer(
                child: Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.borderGrey, width: 2),
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
              ),
              IgnorePointer(
                child: BlocBuilder<CodeInputCubit, CodeInputState>(
                  builder: (context, state) {
                    return Row(
                      children: [
                        for (int i = 0; i < length; i++)
                          Expanded(
                            child: Container(
                              decoration: BoxDecoration(
                                border: i == state.activeIndex
                                    ? Border.all(color: AppColors.red, width: 2)
                                    : null,
                                borderRadius: BorderRadius.circular(18),
                              ),
                              padding: const EdgeInsets.only(bottom: 20),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  Text(
                                    state.charAt(i),
                                    style: GoogleFonts.inter(
                                      fontSize: 34,
                                      fontWeight: FontWeight.w600,
                                      height: 1.1,
                                      color: AppColors.black,
                                    ),
                                  ),
                                  Container(
                                    width: 55,
                                    height: 2,
                                    color: i == state.activeIndex
                                        ? AppColors.red
                                        : AppColors.lineGrey,
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
