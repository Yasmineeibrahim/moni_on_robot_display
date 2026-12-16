import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:moni_on_robot_display/app_colors.dart';

/// A grey pill with one choice per label; the selected one is filled red.
class ModelViewingBar extends StatelessWidget {
  final List<String> labels;
  final int selected;
  final ValueChanged<int> onSelected;

  const ModelViewingBar({
    super.key,
    required this.labels,
    required this.selected,
    required this.onSelected,
  });

  static const double height = 60;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: const Color(0xFFD9D9D9),
        borderRadius: BorderRadius.circular(height / 2),
      ),
      child: Row(
        children: [
          for (int i = 0; i < labels.length; i++)
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onSelected(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  height: height,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: i == selected
                          ? const [AppColors.red, AppColors.darkRed]
                          : const [Colors.transparent, Colors.transparent],
                    ),
                    borderRadius: BorderRadius.circular(height / 2),
                  ),
                  child: Text(
                    labels[i],
                    style: GoogleFonts.inter(
                      fontSize: 21,
                      fontWeight: FontWeight.w700,
                      color: i == selected ? AppColors.white : AppColors.black,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
