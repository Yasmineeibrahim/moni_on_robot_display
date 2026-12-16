import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:moni_on_robot_display/app_colors.dart';
import 'package:moni_on_robot_display/custom widgets/layout/big_title.dart';
import 'package:moni_on_robot_display/custom widgets/layout/design_canvas.dart';
import 'package:moni_on_robot_display/settings/cubits/settings_cubit.dart';
import 'package:moni_on_robot_display/settings/cubits/settings_state.dart';

/// Shows which robot the app is connected to.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => SettingsCubit()..load(),
      child: Scaffold(
        backgroundColor: AppColors.white,
        body: DesignCanvas(
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              const Positioned(
                top: 60,
                left: -300,
                right: -300,
                child: BigTitle('SETTINGS', fontSize: 200),
              ),
              Positioned(
                left: 60,
                right: 60,
                top: 400,
                child: BlocBuilder<SettingsCubit, SettingsState>(
                  builder: (context, state) => Column(
                    children: [
                      _Row(
                        label: 'Robot IP',
                        value: state.hasRobot ? state.ip : 'Not connected',
                      ),
                      const SizedBox(height: 24),
                      _Row(
                        label: 'Port',
                        value: state.hasRobot ? '${state.port}' : '-',
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  final String label;
  final String value;

  const _Row({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.borderGrey, width: 2),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 30,
              fontWeight: FontWeight.w300,
              color: AppColors.textDark,
            ),
          ),
          const Spacer(),
          Text(
            value,
            style: GoogleFonts.inter(
              fontSize: 30,
              fontWeight: FontWeight.w600,
              color: AppColors.black,
            ),
          ),
        ],
      ),
    );
  }
}
