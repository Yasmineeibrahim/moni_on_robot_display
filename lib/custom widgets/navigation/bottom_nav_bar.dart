import 'package:flutter/material.dart';
import 'package:moni_on_robot_display/app_colors.dart';
import 'package:moni_on_robot_display/painters/nav_glow_painter.dart';

/// The black bar at the bottom: 2D, 3D model, scan, target, chart, report.
class BottomNavBar extends StatelessWidget {
  final int selected;
  final ValueChanged<int> onSelected;

  const BottomNavBar({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  static const double height = 88;
  static const Color _idle = Color(0xFF8C8C8C);

  /// Icon and the size of its picture. The 2D picture has a wide empty border,
  /// so it is drawn larger and cropped.
  static const List<(String, double)> _icons = [
    ('lib/assets/nav-2d-icon_image-40@2x.png', 74),
    ('lib/assets/nav-3d-model-icon-active_image-46@2x.png', 46),
    ('lib/assets/nav-scan-add-icon_image-42@2x.png', 40),
    ('lib/assets/nav-target-icon_image-43@2x.png', 43),
    ('lib/assets/nav-chart-icon_image-44@2x.png', 38),
    ('lib/assets/nav-report-settings-icon_image-52@2x.png', 41),
  ];

  /// The 3D icon is drawn in red already, the others in grey.
  static const int _redIcon = 1;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      clipBehavior: Clip.antiAlias,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      decoration: BoxDecoration(
        color: AppColors.black,
        borderRadius: BorderRadius.circular(height / 2),
      ),
      child: Row(
        children: [
          for (int i = 0; i < _icons.length; i++)
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onSelected(i),
                child: CustomPaint(
                  painter: i == selected ? NavGlowPainter() : null,
                  child: SizedBox(
                    height: height,
                    child: ClipRect(
                      child: Center(
                        child: Image.asset(
                          _icons[i].$1,
                          width: _icons[i].$2,
                          height: _icons[i].$2,
                          fit: BoxFit.cover,
                          color: _tint(i),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  /// Recolours an icon when its own colour does not match its state.
  Color? _tint(int i) {
    if (i == selected) return i == _redIcon ? null : AppColors.red;
    return i == _redIcon ? _idle : null;
  }
}
