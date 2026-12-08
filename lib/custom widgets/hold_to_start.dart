import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:moni_on_robot_display/app_colors.dart';
import 'package:moni_on_robot_display/custom widgets/record_button/widget/record_button.dart';
import 'package:moni_on_robot_display/scanning/cubits/scan_bloc.dart';
import 'package:moni_on_robot_display/scanning/cubits/scan_event.dart';
import 'package:moni_on_robot_display/scanning/cubits/scan_state.dart';

/// The "Press & Hold" button. Sends the start once, when the hold completes.
class HoldToStart extends StatelessWidget {
  final ScanBloc bloc;

  const HoldToStart({super.key, required this.bloc});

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
