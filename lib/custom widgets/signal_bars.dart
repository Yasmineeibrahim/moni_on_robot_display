import 'package:flutter/material.dart';
import 'package:moni_on_robot_display/app_colors.dart';

/// Wi-Fi strength as four bars; [bars] of them are filled.
class SignalBars extends StatelessWidget {
  final int bars;
  final double height;

  const SignalBars({super.key, required this.bars, this.height = 34});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisSize: MainAxisSize.min,
        children: [
          for (int i = 1; i <= 4; i++)
            Container(
              width: 7,
              height: height * i / 4,
              margin: const EdgeInsets.only(left: 4),
              decoration: BoxDecoration(
                color: i <= bars ? AppColors.red : AppColors.lineGrey,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
        ],
      ),
    );
  }
}
