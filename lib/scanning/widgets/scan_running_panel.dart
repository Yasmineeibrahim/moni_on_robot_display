import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:moni_on_robot_display/app_colors.dart';
import 'package:moni_on_robot_display/custom widgets/borderd_button.dart';
import 'package:moni_on_robot_display/custom widgets/red_button.dart';
import 'package:moni_on_robot_display/models/scan_progress.dart';
import 'package:moni_on_robot_display/scanning/cubits/scan_bloc.dart';
import 'package:moni_on_robot_display/scanning/cubits/scan_event.dart';
import 'package:moni_on_robot_display/scanning/cubits/scan_state.dart';
import 'package:moni_on_robot_display/scanning/models/scan_mode.dart';

/// Shown while the robot scans: what it is doing, the controls, and the
/// big red STOP button.
class ScanRunningPanel extends StatelessWidget {
  final ScanMode mode;

  const ScanRunningPanel({super.key, required this.mode});

  @override
  Widget build(BuildContext context) {
    final ScanBloc bloc = context.read<ScanBloc>();

    return BlocBuilder<ScanBloc, ScanState>(
      builder: (context, state) {
        final ScanProgress progress = state.progress;
        final bool finished = state.status == ScanStatus.finished;

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              finished
                  ? 'Scan finished'
                  : (state.paused ? 'paused' : progress.mode).toUpperCase(),
              style: GoogleFonts.inter(
                fontSize: 48,
                fontWeight: FontWeight.w800,
                color: AppColors.black,
              ),
            ),
            if (progress.message.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                progress.message,
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  fontSize: 26,
                  fontWeight: FontWeight.w400,
                  color: AppColors.textDark,
                ),
              ),
            ],
            const SizedBox(height: 20),
            _Info('Coverage', progress.coverageText),
            _Info('Phase', progress.phase.isEmpty ? '-' : progress.phase),
            _Info('Quality', progress.quality.isEmpty ? '-' : progress.quality),
            _Info('3D frames', progress.frames?.toString() ?? '-'),
            const SizedBox(height: 24),
            if (finished)
              RedButton(
                text: 'Done',
                width: 378,
                onTap: () => Navigator.of(context).pop(),
              )
            else ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  BorderedButton(
                    text: state.paused ? 'Resume' : 'Pause',
                    onTap: () => bloc.add(
                      state.paused
                          ? const ScanResumeRequested()
                          : const ScanPauseRequested(),
                    ),
                  ),
                  if (mode == ScanMode.specificArea) ...[
                    const SizedBox(width: 20),
                    BorderedButton(
                      text: 'Enough',
                      onTap: () => bloc.add(const ScanFinishRequested()),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 20),
              RedButton(
                text: 'STOP',
                width: 520,
                onTap: () => bloc.add(const ScanStopRequested()),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _Info extends StatelessWidget {
  final String label;
  final String value;

  const _Info(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 420,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(
          children: [
            Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 26,
                fontWeight: FontWeight.w300,
                color: AppColors.textDark,
              ),
            ),
            const Spacer(),
            Text(
              value,
              style: GoogleFonts.inter(
                fontSize: 26,
                fontWeight: FontWeight.w600,
                color: AppColors.black,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
