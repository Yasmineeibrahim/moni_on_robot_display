import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:moni_on_robot_display/app_colors.dart';
import 'package:moni_on_robot_display/custom widgets/layout/big_title.dart';
import 'package:moni_on_robot_display/custom widgets/buttons/borderd_button.dart';
import 'package:moni_on_robot_display/custom widgets/layout/design_canvas.dart';
import 'package:moni_on_robot_display/deviation and viewing/screens/home_screen.dart';
import 'package:moni_on_robot_display/custom widgets/buttons/red_button.dart';
import 'package:moni_on_robot_display/scanning/cubits/scan_bloc.dart';
import 'package:moni_on_robot_display/scanning/cubits/scan_event.dart';
import 'package:moni_on_robot_display/scanning/cubits/scan_state.dart';
import 'package:moni_on_robot_display/scanning/models/scan_mode.dart';
import 'package:moni_on_robot_display/custom widgets/scan/live_map.dart';
import 'package:moni_on_robot_display/custom widgets/scan/scan_stats_card.dart';

class ScanningProgress extends StatelessWidget {
  final ScanMode mode;

  const ScanningProgress({super.key, required this.mode});

  @override
  Widget build(BuildContext context) {
    final ScanBloc bloc = context.read<ScanBloc>();

    return Scaffold(
      backgroundColor: AppColors.white,
      body: DesignCanvas(
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            const Positioned(
              top: 40,
              left: -300,
              right: -300,
              child: BigTitle('MAPPING', fontSize: 180),
            ),
            Positioned(
              left: 40,
              right: 40,
              top: 230,
              child: BlocBuilder<ScanBloc, ScanState>(
                buildWhen: (a, b) =>
                    a.status != b.status ||
                    a.paused != b.paused ||
                    a.progress.message != b.progress.message ||
                    a.progress.phase != b.progress.phase ||
                    a.progress.quality != b.progress.quality,
                builder: (context, state) {
                  final String info = [
                    if (state.progress.phase.isNotEmpty)
                      'Phase: ${state.progress.phase}',
                    if (state.progress.quality.isNotEmpty)
                      'Quality: ${state.progress.quality}',
                  ].join('  ·  ');
                  return Column(
                    children: [
                      Text(
                        switch (state) {
                          ScanState(status: ScanStatus.finished) =>
                            'Scan finished',
                          ScanState(paused: true) => 'Paused',
                          _ => state.progress.message.isEmpty
                              ? 'Scanning...'
                              : state.progress.message,
                        },
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.inter(
                          fontSize: 28,
                          fontWeight: FontWeight.w200,
                          color: AppColors.textDark,
                        ),
                      ),
                      if (info.isNotEmpty)
                        Text(
                          info,
                          style: GoogleFonts.inter(
                            fontSize: 18,
                            fontWeight: FontWeight.w300,
                            color: AppColors.textDark,
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
            const Positioned(
              left: 40,
              right: 40,
              top: 375,
              height: 430,
              child: LiveMap(),
            ),
            const Positioned(
              left: 60,
              right: 60,
              top: 830,
              child: ScanStatsCard(),
            ),
            Positioned(
              left: 40,
              right: 40,
              top: 1090,
              child: BlocBuilder<ScanBloc, ScanState>(
                buildWhen: (a, b) =>
                    a.status != b.status || a.paused != b.paused,
                builder: (context, state) {
                  if (state.status == ScanStatus.finished) {
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        BorderedButton(
                          text: 'Rescan',
                          onTap: () => bloc.add(const ScanAgainRequested()),
                        ),
                        const SizedBox(width: 24),
                        RedButton(
                          text: 'Go to Home',
                          onTap: () => Navigator.of(context).pushAndRemoveUntil(
                            MaterialPageRoute(
                              builder: (_) => HomeScreen(
                                fromScan: true,
                                scanSession: bloc.state.session,
                              ),
                            ),
                            (route) => false,
                          ),
                        ),
                      ],
                    );
                  }
                  return Row(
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
                        const SizedBox(width: 16),
                        BorderedButton(
                          text: 'Enough',
                          onTap: () => bloc.add(const ScanFinishRequested()),
                        ),
                      ],
                      const SizedBox(width: 16),
                      RedButton(
                        text: 'STOP',
                        onTap: () => bloc.add(const ScanStopRequested()),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
