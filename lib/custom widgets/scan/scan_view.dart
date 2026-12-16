import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:moni_on_robot_display/app_colors.dart';
import 'package:moni_on_robot_display/custom widgets/layout/big_title.dart';
import 'package:moni_on_robot_display/custom widgets/layout/design_canvas.dart';
import 'package:moni_on_robot_display/custom widgets/layout/fading_image.dart';
import 'package:moni_on_robot_display/custom widgets/top_bar/widget/top_bar.dart';
import 'package:moni_on_robot_display/scanning/cubits/scan_bloc.dart';
import 'package:moni_on_robot_display/scanning/cubits/scan_event.dart';
import 'package:moni_on_robot_display/scanning/cubits/scan_state.dart';
import 'package:moni_on_robot_display/scanning/models/scan_mode.dart';
import 'package:moni_on_robot_display/scanning/screens/scanning_progress.dart';
import 'package:moni_on_robot_display/custom widgets/scan/hold_to_start.dart';
import 'package:moni_on_robot_display/custom widgets/scan/whole_area_dialog.dart';
import 'package:moni_on_robot_display/settings/screens/settings_screen.dart';

class ScanView extends StatelessWidget {
  final ScanMode mode;

  const ScanView({super.key, required this.mode});

  @override
  Widget build(BuildContext context) {
    final ScanBloc bloc = context.read<ScanBloc>();

    return BlocListener<ScanBloc, ScanState>(
      listenWhen: (previous, current) =>
          previous.status != ScanStatus.confirming &&
          current.status == ScanStatus.confirming,
      listener: (context, state) async {
        // let the red fill finish expanding before the pop-up appears
        await Future.delayed(const Duration(milliseconds: 350));
        if (!context.mounted) return;
        final bool start = await showWholeAreaDialog(context);
        bloc.add(
          start ? const ScanStartConfirmed() : const ScanStartCancelled(),
        );
      },
      child: BlocBuilder<ScanBloc, ScanState>(
        buildWhen: (a, b) => a.isScanning != b.isScanning,
        builder: (context, scan) => scan.isScanning
            ? ScanningProgress(mode: mode)
            : Scaffold(
                backgroundColor: AppColors.white,
                body: DesignCanvas(
                  backdropTop: 300,
                  backdrop: const FadingImage(asset: 'lib/assets/image 10.png'),
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      const Positioned(
                        top: 83,
                        left: -300,
                        right: -300,
                        child: BigTitle('SCAN'),
                      ),
                      Positioned(
                        left: 0,
                        right: 0,
                        top: 24,
                        child: TopBar(
                          onSettingsTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const SettingsScreen(),
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 38,
                        child: HoldToStart(bloc: bloc),
                      ),
                    ],
                  ),
                ),
              ),
      ),
    );
  }
}
