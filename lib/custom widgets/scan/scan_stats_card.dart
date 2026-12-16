import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:moni_on_robot_display/app_colors.dart';
import 'package:moni_on_robot_display/custom widgets/scan/progress_bar.dart';
import 'package:moni_on_robot_display/models/scan_progress.dart';
import 'package:moni_on_robot_display/scanning/cubits/scan_bloc.dart';
import 'package:moni_on_robot_display/scanning/cubits/scan_state.dart';
import 'package:moni_on_robot_display/custom widgets/scan/scan_stat.dart';

/// Card under the live map: map progress bar plus time, area and points.
class ScanStatsCard extends StatelessWidget {
  const ScanStatsCard({super.key});

  static String _elapsed(DateTime? start) {
    final Duration d =
        start == null ? Duration.zero : DateTime.now().difference(start);
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(d.inHours)}:${two(d.inMinutes % 60)}:${two(d.inSeconds % 60)}';
  }

  static String _thousands(int n) => n.toString().replaceAllMapped(
        RegExp(r'\B(?=(\d{3})+(?!\d))'),
        (_) => ',',
      );

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ScanBloc, ScanState>(
      builder: (context, state) {
        final ScanProgress progress = state.progress;
        // the robot's own figures if it sends them, else from the map picture
        final double? area =
            state.scanAreaM2 ?? progress.areaM2 ?? state.mapAreaM2;
        final int? points = progress.points ?? state.mapPoints;

        return Container(
          padding: const EdgeInsets.fromLTRB(32, 26, 32, 22),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(32),
            boxShadow: [
              BoxShadow(
                color: AppColors.black.withValues(alpha: 0.12),
                blurRadius: 30,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Text(
                    'Map Progress',
                    style: GoogleFonts.inter(
                      fontSize: 24,
                      fontWeight: FontWeight.w600,
                      color: AppColors.black,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    progress.coverage == null ? '-' : progress.coverageText,
                    style: GoogleFonts.inter(
                      fontSize: 24,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textDark,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              AppProgressBar(
                // exploring everything has no percentage: show it is working
                value: progress.coverage == null &&
                        state.status == ScanStatus.running &&
                        !state.paused
                    ? null
                    : progress.progress,
              ),
              const SizedBox(height: 22),
              const Divider(height: 1, color: Color(0xFFE6E6E6)),
              const SizedBox(height: 18),
              IntrinsicHeight(
                child: Row(
                  children: [
                    ScanStat(
                      icon: Icons.access_time,
                      label: 'Time',
                      value: _elapsed(state.startedAt),
                    ),
                    const VerticalDivider(width: 1, color: Color(0xFFE6E6E6)),
                    ScanStat(
                      icon: Icons.location_on,
                      label: 'Area',
                      value:
                          area == null ? '-' : '${area.toStringAsFixed(1)} m²',
                    ),
                    const VerticalDivider(width: 1, color: Color(0xFFE6E6E6)),
                    ScanStat(
                      icon: Icons.layers,
                      label: 'Points',
                      value: points == null ? '-' : _thousands(points),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
