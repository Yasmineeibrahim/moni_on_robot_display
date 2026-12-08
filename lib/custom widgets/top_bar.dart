import 'package:flutter/material.dart';
import 'package:moni_on_robot_display/app_colors.dart';
import 'package:moni_on_robot_display/custom widgets/top_bar_chip.dart';

/// Status bar shown at the top of the app screens. Sized for the
/// 834 wide design canvas.
///
/// On the left a single icon opens and closes the status chips: tapping it
/// spreads them out beside it, tapping again folds them back under it.
class TopBar extends StatefulWidget {
  final String batteryText;
  final String robotText;
  final VoidCallback? onProfileTap;
  final VoidCallback? onSettingsTap;

  const TopBar({
    super.key,
    this.batteryText = '93%',
    this.robotText = '100%',
    this.onProfileTap,
    this.onSettingsTap,
  });

  @override
  State<TopBar> createState() => _TopBarState();
}

class _TopBarState extends State<TopBar> with SingleTickerProviderStateMixin {
  static const double gap = 16;
  static const double step = TopBarChip.size + gap;

  late final AnimationController controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 450),
  );

  bool get open => controller.value > 0 && !controller.isDismissed;

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  void toggle() {
    if (controller.status == AnimationStatus.forward ||
        controller.status == AnimationStatus.completed) {
      controller.reverse();
    } else {
      controller.forward();
    }
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> chips = [
      const TopBarChip(asset: 'lib/assets/image 22.png', iconSize: 44),
      TopBarChip(
        asset: 'lib/assets/image 23.png',
        label: widget.batteryText,
        iconSize: 34,
      ),
      TopBarChip(
        asset: 'lib/assets/image 24.png',
        label: widget.robotText,
        iconSize: 34,
      ),
      const TopBarChip(asset: 'lib/assets/image 25.png', iconSize: 38),
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: Row(
        children: [
          AnimatedBuilder(
            animation: controller,
            builder: (context, _) {
              return SizedBox(
                width: TopBarChip.size + step * chips.length,
                height: TopBarChip.size,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    // chips slide out from under the toggle, one after another
                    for (int i = 0; i < chips.length; i++)
                      Builder(builder: (context) {
                        final double t = CurvedAnimation(
                          parent: controller,
                          curve: Interval(
                            i * 0.15,
                            0.55 + i * 0.15,
                            curve: Curves.easeOutBack,
                          ),
                          reverseCurve: Interval(
                            (chips.length - 1 - i) * 0.15,
                            0.55 + (chips.length - 1 - i) * 0.15,
                            curve: Curves.easeInCubic,
                          ),
                        ).value;
                        return Positioned(
                          left: step * (i + 1) * t,
                          top: 0,
                          child: IgnorePointer(
                            ignoring: !open,
                            child: Opacity(
                              opacity: t.clamp(0.0, 1.0),
                              child: chips[i],
                            ),
                          ),
                        );
                      }),
                    // the toggle icon, always on top
                    Positioned(
                      left: 0,
                      top: 0,
                      child: GestureDetector(
                        onTap: toggle,
                        child: TopBarChip(
                          iconWidget: AnimatedIcon(
                            icon: AnimatedIcons.menu_close,
                            progress: controller,
                            size: 38,
                            color: AppColors.black,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          const Spacer(),
          TopBarChip(
            asset: 'lib/assets/image 55.png',
            iconSize: 38,
            onTap: widget.onProfileTap,
          ),
          const SizedBox(width: 6),
          TopBarChip(
            asset: 'lib/assets/image 27.png',
            iconSize: 34,
            onTap: widget.onSettingsTap,
          ),
        ],
      ),
    );
  }
}
