import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:moni_on_robot_display/app_colors.dart';

class CodeInput extends StatefulWidget {
  final int length;
  final double width;
  final double height;
  final ValueChanged<String>? onChanged;

  const CodeInput({
    super.key,
    this.length = 5,
    this.width = 489,
    this.height = 86,
    this.onChanged,
  });

  @override
  State<CodeInput> createState() => _CodeInputState();
}

class _CodeInputState extends State<CodeInput> {
  final TextEditingController controller = TextEditingController();

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.width,
      height: widget.height,
      child: Stack(
        children: [
          Positioned.fill(
            child: Opacity(
              opacity: 0,
              child: TextField(
                controller: controller,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(widget.length),
                ],
                showCursor: false,
                enableInteractiveSelection: false,
                decoration: const InputDecoration(border: InputBorder.none),
                onChanged: widget.onChanged,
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
            child: ValueListenableBuilder<TextEditingValue>(
              valueListenable: controller,
              builder: (context, value, child) {
                final String text = value.text;
                final int activeIndex = text.length.clamp(0, widget.length - 1);
                return Row(
                  children: [
                    for (int i = 0; i < widget.length; i++)
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            border: i == activeIndex
                                ? Border.all(color: AppColors.red, width: 2)
                                : null,
                            borderRadius: BorderRadius.circular(18),
                          ),
                          padding: const EdgeInsets.only(bottom: 20),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Text(
                                i < text.length ? text[i] : '',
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
                                color: i == activeIndex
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
    );
  }
}
