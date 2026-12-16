import 'package:flutter/material.dart';
import 'package:moni_on_robot_display/app_colors.dart';
import 'package:moni_on_robot_display/custom widgets/buttons/round_icon_button.dart';
import 'package:moni_on_robot_display/custom widgets/layout/big_title.dart';
import 'package:moni_on_robot_display/custom widgets/layout/design_canvas.dart';
import 'package:moni_on_robot_display/custom widgets/orbit_rings/widget/orbit_rings.dart';
import 'package:moni_on_robot_display/settings/screens/settings_list.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: DesignCanvas(
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            const Positioned.fill(
              child: OrbitRings(center: Offset(417, 490)),
            ),
            const Positioned(
              top: 105,
              left: -300,
              right: -300,
              child: BigTitle('SETTINGS', fontSize: 164),
            ),
            const Positioned(
              left: 0,
              right: 0,
              top: 288,
              bottom: 130,
              child: Settings(),
            ),
            Positioned(
              left: 40,
              bottom: 40,
              child: RoundIconButton(
                icon: Icons.arrow_back,
                onTap: () => Navigator.of(context).maybePop(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
