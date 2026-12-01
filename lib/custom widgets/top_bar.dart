import 'package:flutter/material.dart';
import 'package:moni_on_robot_display/custom widgets/top_bar_chip.dart';

/// Status bar shown at the top of the app screens. Sized for the
/// 834 wide design canvas.
class TopBar extends StatelessWidget {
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
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: Row(
        spacing: 16,
        children: [
          const TopBarChip(asset: 'lib/assets/image 22.png', iconSize: 44),
          TopBarChip(
            asset: 'lib/assets/image 23.png',
            label: batteryText,
            iconSize: 34,
          ),
          TopBarChip(
            asset: 'lib/assets/image 24.png',
            label: robotText,
            iconSize: 34,
          ),
          const TopBarChip(asset: 'lib/assets/image 25.png', iconSize: 38),
          const Spacer(),
          TopBarChip(
            asset: 'lib/assets/image 55.png',
            iconSize: 38,
            onTap: onProfileTap,
          ),
          const SizedBox(width: 6),
          TopBarChip(
            asset: 'lib/assets/image 27.png',
            iconSize: 34,
            onTap: onSettingsTap,
          ),
        ],
      ),
    );
  }
}
