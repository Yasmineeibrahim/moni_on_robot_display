import 'package:flutter/material.dart';
import 'package:moni_on_robot_display/app_colors.dart';

/// A floating upright capsule of round icon buttons; the selected one is
/// filled red and glows.
class SideOptionsBar extends StatelessWidget {
  final List<IconData> icons;
  final int selected;
  final ValueChanged<int> onSelected;

  const SideOptionsBar({
    super.key,
    required this.icons,
    required this.selected,
    required this.onSelected,
  });

  static const double _button = 56;
  static const double _padding = 7;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(_padding),
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(_button / 2 + _padding),
        border: Border.all(color: const Color(0xFFE6E6EA), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withValues(alpha: 0.10),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (int i = 0; i < icons.length; i++) ...[
            if (i > 0) const SizedBox(height: 8),
            GestureDetector(
              onTap: () => onSelected(i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                width: _button,
                height: _button,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: i == selected
                        ? const [AppColors.red, AppColors.darkRed]
                        : const [Color(0xFFF4F4F6), Color(0xFFF4F4F6)],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.red
                          .withValues(alpha: i == selected ? 0.40 : 0),
                      blurRadius: 16,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Icon(
                  icons[i],
                  size: 28,
                  color: i == selected ? AppColors.white : AppColors.textDark,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
