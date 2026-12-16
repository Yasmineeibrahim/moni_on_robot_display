import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:moni_on_robot_display/app_colors.dart';
import 'package:moni_on_robot_display/custom widgets/layout/big_title.dart';
import 'package:moni_on_robot_display/custom widgets/buttons/bottom_selected.dart';
import 'package:moni_on_robot_display/custom widgets/buttons/button_unselected.dart';
import 'package:moni_on_robot_display/custom widgets/layout/design_canvas.dart';
import 'package:moni_on_robot_display/custom widgets/floor_plan_3d/widget/floor_plan_3d.dart';
import 'package:moni_on_robot_display/custom widgets/top_bar/widget/top_bar.dart';
import 'package:moni_on_robot_display/scanning/cubits/scan_options_cubit.dart';
import 'package:moni_on_robot_display/scanning/models/scan_mode.dart';
import 'package:moni_on_robot_display/settings/screens/settings_screen.dart';

import 'package:moni_on_robot_display/scanning/screens/scan_select_area.dart';
import 'package:moni_on_robot_display/scanning/screens/scanning_confirmation.dart';

/// Lets the user choose between scanning chosen rooms or the whole floor.
/// The picked option shows as the selected (pink) button and its floor plan.
///
/// Tap an option to select it; tap the selected option again to continue to
/// the scan screen.
class ScanOptions extends StatelessWidget {
  /// Address of the robot on the Wi-Fi, passed on to the scan screen.
  final String baseUrl;

  const ScanOptions({super.key, required this.baseUrl});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
        create: (_) => ScanOptionsCubit(),
        child: Scaffold(
          backgroundColor: AppColors.white,
          body: DesignCanvas(
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                const Positioned(
                  top: 80,
                  left: -300,
                  right: -300,
                  child: BigTitle('SCAN', fontSize: 320),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  top: 375,
                  child: Text(
                    'How would you like to scan?',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(
                      fontSize: 36,
                      fontWeight: FontWeight.w400,
                      color: AppColors.textDark,
                    ),
                  ),
                ),
                // floor plan that matches the selected option
                Positioned(
                  left: 0,
                  right: 0,
                  top: 430,
                  height: 520,
                  child: BlocBuilder<ScanOptionsCubit, ScanMode>(
                    builder: (context, mode) =>
                        FloorPlan3D(wholeArea: mode == ScanMode.wholeArea),
                  ),
                ),
                Positioned(
                  left: 80,
                  right: 80,
                  top: 980,
                  child: BlocBuilder<ScanOptionsCubit, ScanMode>(
                    builder: (context, mode) => Column(
                      children: [
                        _option(
                          context,
                          mode,
                          ScanMode.specificArea,
                          'Select Specific Area',
                          'lib/assets/scan-layers-icon.png',
                        ),
                        const SizedBox(height: 24),
                        _option(
                          context,
                          mode,
                          ScanMode.wholeArea,
                          'Explore The Whole Area',
                          'lib/assets/scan-area-icon.png',
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  top: 24,
                  child: TopBar(
                    onSettingsTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const SettingsScreen()),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ));
  }

  Widget _option(
    BuildContext context,
    ScanMode mode,
    ScanMode value,
    String text,
    String icon,
  ) {
    void select() {
      if (context.read<ScanOptionsCubit>().select(value)) {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => value == ScanMode.specificArea
                ? ScanSelectArea(baseUrl: baseUrl)
                : ScanningConfirmation(baseUrl: baseUrl, mode: value),
          ),
        );
      }
    }

    return mode == value
        ? BottomSelected(text: text, iconAsset: icon, onTap: select)
        : ButtonUnselected(text: text, iconAsset: icon, onTap: select);
  }
}
