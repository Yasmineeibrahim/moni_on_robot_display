import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:moni_on_robot_display/app_colors.dart';
import 'package:moni_on_robot_display/custom widgets/big_title.dart';
import 'package:moni_on_robot_display/custom widgets/design_canvas.dart';
import 'package:moni_on_robot_display/custom widgets/fading_image.dart';
import 'package:moni_on_robot_display/custom widgets/record_button.dart';
import 'package:moni_on_robot_display/custom widgets/top_bar.dart';
import 'package:moni_on_robot_display/scanning/cubits/scan_bloc.dart';
import 'package:moni_on_robot_display/scanning/cubits/scan_event.dart';
import 'package:moni_on_robot_display/scanning/cubits/scan_state.dart';
import 'package:moni_on_robot_display/scanning/services/robot_service.dart';

class ScanningConfirmation extends StatelessWidget {
  /// Address of the robot on the Wi-Fi, e.g. http://192.168.1.42:8000
  final String baseUrl;

  const ScanningConfirmation({super.key, required this.baseUrl});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ScanBloc(RobotService(baseUrl: baseUrl))
        ..add(const ScanConnectRequested()),
      child: const _ScanView(),
    );
  }
}

class _ScanView extends StatelessWidget {
  const _ScanView();

  @override
  Widget build(BuildContext context) {
    final ScanBloc bloc = context.read<ScanBloc>();

    return Scaffold(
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
            const Positioned(left: 0, right: 0, top: 24, child: TopBar()),
            Positioned(
              left: 0,
              right: 0,
              bottom: 38,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  BlocBuilder<ScanBloc, ScanState>(
                    builder: (context, state) => GestureDetector(
                      onTap: state.canRetryConnection
                          ? () => bloc.add(const ScanConnectRequested())
                          : null,
                      child: Text(
                        state.message,
                        style: GoogleFonts.inter(
                          fontSize: 28,
                          fontWeight: FontWeight.w500,
                          color: state.hasError
                              ? AppColors.red
                              : AppColors.textDark,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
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
              ),
            ),
          ],
        ),
      ),
    );
  }
}
