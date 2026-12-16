import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:moni_on_robot_display/app_colors.dart';
import 'package:moni_on_robot_display/custom widgets/top_bar/cubit/robot_status_cubit.dart';
import 'package:moni_on_robot_display/custom widgets/top_bar/cubit/robot_status_state.dart';
import 'package:moni_on_robot_display/custom widgets/top_bar/cubit/top_bar_cubit.dart';
import 'package:moni_on_robot_display/custom widgets/top_bar/cubit/top_bar_state.dart';
import 'package:moni_on_robot_display/custom widgets/top_bar/widget/top_bar_chip.dart';

class TopBar extends StatelessWidget {
  final VoidCallback? onProfileTap;
  final VoidCallback? onSettingsTap;
  final bool profileActive;

  const TopBar({
    super.key,
    this.onProfileTap,
    this.onSettingsTap,
    this.profileActive = false,
  });

  static const double gap = 16;
  static const double step = TopBarChip.size + gap;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => RobotStatusCubit()..check(),
      child: BlocBuilder<RobotStatusCubit, RobotStatusState>(
        builder: (context, robot) => _bar(robot),
      ),
    );
  }

  Widget _bar(RobotStatusState robot) {
    final int? battery = robot.battery;
    final int? wheels = robot.wheels;
    final List<Widget> chips = [
      if (robot.connected)
        const TopBarChip(asset: 'lib/assets/image 22.png', iconSize: 44)
      else
        const TopBarChip(
          iconWidget: Icon(
            Icons.wifi_off_rounded,
            size: 36,
            color: AppColors.red,
          ),
        ),
      TopBarChip(
        asset: 'lib/assets/image 23.png',
        label: battery == null ? '--' : '$battery%',
        labelColor: robot.batteryLow ? AppColors.red : AppColors.black,
        iconSize: 34,
      ),
      TopBarChip(
        asset: 'lib/assets/image 24.png',
        label: wheels == null ? '--' : '$wheels%',
        labelColor: robot.wheelsBad ? AppColors.red : AppColors.black,
        iconSize: 34,
      ),
      const TopBarChip(asset: 'lib/assets/image 25.png', iconSize: 38),
    ];

    return BlocProvider(
      create: (_) => TopBarCubit(),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28),
        child: Row(
          children: [
            BlocBuilder<TopBarCubit, TopBarState>(
              builder: (context, state) {
                return SizedBox(
                  width: TopBarChip.size + step * chips.length,
                  height: TopBarChip.size,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      // chips slide out from under the toggle, one after another
                      for (int i = 0; i < chips.length; i++)
                        Positioned(
                          left: step * (i + 1) * state.chipProgress(i),
                          top: 0,
                          child: IgnorePointer(
                            ignoring: !state.open,
                            child: Opacity(
                              opacity: state.chipProgress(i).clamp(0.0, 1.0),
                              child: chips[i],
                            ),
                          ),
                        ),
                      // the toggle icon, always on top
                      Positioned(
                        left: 0,
                        top: 0,
                        child: GestureDetector(
                          onTap: context.read<TopBarCubit>().toggle,
                          child: TopBarChip(
                            iconWidget: AnimatedIcon(
                              icon: AnimatedIcons.menu_close,
                              progress: AlwaysStoppedAnimation(state.value),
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
              onTap: onProfileTap,
              active: profileActive,
            ),
            const SizedBox(width: 6),
            TopBarChip(
              asset: 'lib/assets/image 27.png',
              iconSize: 34,
              onTap: onSettingsTap,
            ),
          ],
        ),
      ),
    );
  }
}
