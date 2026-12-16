import 'package:flutter/material.dart';
import 'package:moni_on_robot_display/app_colors.dart';

/// A small upright bar of icon buttons; the selected one is filled red.
class SideOptionsBar extends StatelessWidget {
  /// Picture of each option.
  final List<String> icons;
  final int selected;
  final ValueChanged<int> onSelected;

  const SideOptionsBar({
    super.key,
    required this.icons,
    required this.selected,
    required this.onSelected,
  });

  static const double width = 76;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      decoration: BoxDecoration(
        color: const Color(0xFFE4E4E4),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (int i = 0; i < icons.length; i++)
            GestureDetector(
              onTap: () => onSelected(i),
              child: Container(
                width: width,
                height: width,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: i == selected ? AppColors.red : null,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Image.asset(icons[i], width: 46, height: 46),
              ),
            ),
        ],
      ),
    );
  }
}
