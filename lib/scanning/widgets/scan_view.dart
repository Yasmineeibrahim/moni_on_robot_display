import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:moni_on_robot_display/app_colors.dart';
import 'package:moni_on_robot_display/custom widgets/big_title.dart';
import 'package:moni_on_robot_display/custom widgets/design_canvas.dart';
import 'package:moni_on_robot_display/custom widgets/fading_image.dart';
import 'package:moni_on_robot_display/custom widgets/record_button/widget/record_button.dart';
import 'package:moni_on_robot_display/custom widgets/top_bar/widget/top_bar.dart';
import 'package:moni_on_robot_display/scanning/cubits/scan_bloc.dart';
import 'package:moni_on_robot_display/scanning/cubits/scan_event.dart';
import 'package:moni_on_robot_display/scanning/cubits/scan_state.dart';
import 'package:moni_on_robot_display/scanning/models/scan_mode.dart';
import 'package:moni_on_robot_display/scanning/widgets/scan_running_panel.dart';
import 'package:moni_on_robot_display/settings/screens/settings_screen.dart';

class ScanView extends StatelessWidget {
  final ScanMode mode;

  const ScanView({super.key, required this.mode});

  /// Asks before a whole-area scan: the robot drives everywhere it can reach.
  static Future<bool> _confirmWholeArea(BuildContext context) async {
    final bool? start = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        content: const Text(
          'The robot will drive everywhere it can reach. '
          'Make sure stairs and drops are blocked.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Start'),
          ),
        ],
      ),
    );
    return start ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final ScanBloc bloc = context.read<ScanBloc>();

    return BlocListener<ScanBloc, ScanState>(
      listenWhen: (previous, current) =>
          previous.status != ScanStatus.confirming &&
          current.status == ScanStatus.confirming,
      listener: (context, state) async {
        final bool start = await _confirmWholeArea(context);
        bloc.add(
          start ? const ScanStartConfirmed() : const ScanStartCancelled(),
        );
      },
      child: Scaffold(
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
                child: BlocBuilder<ScanBloc, ScanState>(
                  buildWhen: (a, b) =>
                      (a.status == ScanStatus.running ||
                          a.status == ScanStatus.finished) !=
                      (b.status == ScanStatus.running ||
                          b.status == ScanStatus.finished),
                  builder: (context, state) {
                    final bool scanning = state.status == ScanStatus.running ||
                        state.status == ScanStatus.finished;
                    return scanning
                        ? ScanRunningPanel(mode: mode)
                        : _HoldToStart(bloc: bloc);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The "Press & Hold" button. Sends the start once, when the hold completes.
class _HoldToStart extends StatelessWidget {
  final ScanBloc bloc;

  const _HoldToStart({required this.bloc});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        BlocBuilder<ScanBloc, ScanState>(
          buildWhen: (a, b) => a.message != b.message || a.status != b.status,
          builder: (context, state) => state.status == ScanStatus.startFailed
              ? Padding(
                  padding: const EdgeInsets.fromLTRB(60, 0, 60, 16),
                  child: Text(
                    state.message,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(
                      fontSize: 26,
                      fontWeight: FontWeight.w500,
                      color: AppColors.red,
                    ),
                  ),
                )
              : const SizedBox.shrink(),
        ),
        Text(
          'Press & Hold',
          style: GoogleFonts.inter(
            fontSize: 58,
            fontWeight: FontWeight.w800,
            color: AppColors.black,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'To Scan & Create\nYour Digital Twin',
          textAlign: TextAlign.center,
          style: GoogleFonts.inter(
            fontSize: 34,
            fontWeight: FontWeight.w600,
            height: 1.2,
            color: AppColors.black,
          ),
        ),
        const SizedBox(height: 26),
        BlocBuilder<ScanBloc, ScanState>(
          buildWhen: (a, b) => a.canStart != b.canStart,
          builder: (context, state) => RecordButton(
            enabled: state.canStart,
            onCompleted: () => bloc.add(const ScanStartRequested()),
          ),
        ),
      ],
    );
  }
}
