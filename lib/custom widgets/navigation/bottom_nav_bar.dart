import 'package:flutter/material.dart';
import 'package:moni_on_robot_display/app_colors.dart';

/// The floating white bar at the bottom: 2D, 3D model, target, chart,
/// report. A glowing red circle slides to the selected item.
class BottomNavBar extends StatelessWidget {
  final int selected;
  final ValueChanged<int> onSelected;

  const BottomNavBar({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  static const double height = 88;
  static const double _circle = 64;
  static const Duration _slide = Duration(milliseconds: 320);

  /// Icon, the size of its picture, and the shift that centres its drawing.
  /// The 2D picture has a wide empty border, so it is drawn larger and cropped,
  /// and its drawing sits right of and below the middle.
  static const List<(String, double, Offset)> _icons = [
    ('lib/assets/nav-2d-icon_image-40@2x.png', 70, Offset(-5.3, -1.6)),
    ('lib/assets/nav-3d-model-icon-active_image-46@2x.png', 42, Offset.zero),
    ('lib/assets/nav-target-icon_image-43@2x.png', 39, Offset.zero),
    ('lib/assets/nav-chart-icon_image-44@2x.png', 35, Offset.zero),
    ('lib/assets/nav-report-settings-icon_image-52@2x.png', 37, Offset.zero),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(height / 2),
        color: AppColors.white.withValues(alpha: 0.94),
        border: Border.all(color: const Color(0xFFE6E6EA), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withValues(alpha: 0.10),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          AnimatedOpacity(
            duration: _slide,
            opacity: selected < _icons.length ? 1 : 0,
            child: AnimatedAlign(
              duration: _slide,
              curve: Curves.easeOutCubic,
              alignment: Alignment(
                -1 +
                    2 *
                        selected.clamp(0, _icons.length - 1) /
                        (_icons.length - 1),
                0,
              ),
              child: FractionallySizedBox(
                widthFactor: 1 / _icons.length,
                child: Center(
                  child: Container(
                    width: _circle,
                    height: _circle,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [AppColors.red, AppColors.darkRed],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.red.withValues(alpha: 0.40),
                          blurRadius: 16,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          Row(
            children: [
              for (int i = 0; i < _icons.length; i++)
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => onSelected(i),
                    child: SizedBox(
                      height: _circle,
                      child: ClipOval(
                        child: Center(
                          child: Transform.translate(
                            offset: _icons[i].$3,
                            child: Image.asset(
                              _icons[i].$1,
                              width: _icons[i].$2,
                              height: _icons[i].$2,
                              fit: BoxFit.cover,
                              color: i == selected
                                  ? AppColors.white
                                  : const Color(0xFF5C5C63),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
