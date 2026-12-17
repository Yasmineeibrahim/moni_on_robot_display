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
import 'package:moni_on_robot_display/scanning/models/scan_purpose.dart';
import 'package:moni_on_robot_display/custom widgets/purpose_sheet/widget/purpose_sheet.dart';
import 'package:moni_on_robot_display/settings/screens/settings_screen.dart';

import 'package:moni_on_robot_display/scanning/screens/scan_select_area.dart';
import 'package:moni_on_robot_display/scanning/screens/scanning_confirmation.dart';

class ScanOptions extends StatelessWidget {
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
                    'Where should the robot go?',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(
                      fontSize: 36,
                      fontWeight: FontWeight.w400,
                      color: AppColors.textDark,
                    ),
                  ),
                ),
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
                          'Scan A Specific Area',
                          'lib/assets/scanning/scan-layers-icon.png',
                        ),
                        const SizedBox(height: 24),
                        _option(
                          context,
                          mode,
                          ScanMode.wholeArea,
                          'Scan The Whole Area',
                          'lib/assets/scanning/scan-area-icon.png',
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
    Future<void> select() async {
      if (!context.read<ScanOptionsCubit>().select(value)) return;
      final bool whole = value == ScanMode.wholeArea;
      final ScanPurpose? purpose =
          await PurposeSheet.show(context, wholeArea: whole);
      if (purpose == null || !context.mounted) return;
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => whole
              ? ScanningConfirmation(
                  baseUrl: baseUrl,
                  mode: value,
                  purpose: purpose,
                )
              : ScanSelectArea(baseUrl: baseUrl, purpose: purpose),
        ),
      );
    }

    return mode == value
        ? BottomSelected(text: text, iconAsset: icon, onTap: select)
        : ButtonUnselected(text: text, iconAsset: icon, onTap: select);
  }
}
