import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:moni_on_robot_display/app_colors.dart';
import 'package:moni_on_robot_display/custom widgets/layout/design_canvas.dart';
import 'package:moni_on_robot_display/custom widgets/buttons/red_button.dart';
import 'package:moni_on_robot_display/onboarding and connection/cubits/successful_connect_cubit.dart';
import 'package:moni_on_robot_display/onboarding and connection/cubits/successful_connect_state.dart';
import 'package:moni_on_robot_display/painters/check_painter.dart';
import 'package:moni_on_robot_display/painters/signal_rings_painter.dart';
import 'package:moni_on_robot_display/scanning/screens/scan_options.dart';

/// Shown once the robot has joined the Wi-Fi and is reachable.
class SuccessfulConnect extends StatelessWidget {
  final String baseUrl;

  const SuccessfulConnect({super.key, required this.baseUrl});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
        create: (_) => SuccessfulConnectCubit(),
        child: Scaffold(
          backgroundColor: AppColors.white,
          body: Stack(
            fit: StackFit.expand,
            children: [
              // soft red glow, top left
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: Alignment(-1, -0.8),
                    radius: 0.9,
                    colors: [Color(0x33E3141B), Color(0x00E3141B)],
                  ),
                ),
              ),
              // warm fade behind the text, full screen width
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: MediaQuery.sizeOf(context).height * 0.565,
                child:
                    Image.asset('lib/assets/Rectangle 4.png', fit: BoxFit.fill),
              ),
              DesignCanvas(
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    // robot top
                    Positioned(
                      left: 97,
                      top: 259,
                      width: 780,
                      child: Image.asset('lib/assets/image 1.png'),
                    ),
                    // live signal rings sent out from the lidar
                    Positioned(
                      left: 0,
                      top: 0,
                      width: 834,
                      height: 560,
                      child: IgnorePointer(
                        child: RepaintBoundary(
                          child: BlocSelector<SuccessfulConnectCubit,
                              SuccessfulConnectState, double>(
                            selector: (state) => state.signal,
                            builder: (context, signal) => CustomPaint(
                              painter: SignalRingsPainter(signal),
                            ),
                          ),
                        ),
                      ),
                    ),
                    // title
                    Positioned(
                      left: 0,
                      right: 0,
                      top: 872,
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Padding(
                                padding:
                                    const EdgeInsets.only(right: 16, top: 6),
                                child: BlocSelector<SuccessfulConnectCubit,
                                    SuccessfulConnectState, double>(
                                  selector: (state) => state.checkProgress,
                                  builder: (context, check) => CustomPaint(
                                    size: const Size.square(56),
                                    painter: CheckPainter(check),
                                  ),
                                ),
                              ),
                              Text(
                                'Successful',
                                style: GoogleFonts.inter(
                                  fontSize: 65,
                                  fontWeight: FontWeight.w600,
                                  height: 1,
                                  letterSpacing: -2,
                                  color: const Color(0xFFD90000),
                                ),
                              ),
                            ],
                          ),
                          Text(
                            'CONNECTION',
                            style: GoogleFonts.inter(
                              fontSize: 65,
                              fontWeight: FontWeight.w700,
                              height: 1,
                              letterSpacing: -2,
                              color: AppColors.black,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Positioned(
                      left: 110,
                      right: 110,
                      top: 1018,
                      child: Text(
                        'The robot is connected successfully and ready to operate!',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.inter(
                          fontSize: 24,
                          fontWeight: FontWeight.w300,
                          height: 1.2,
                          color: AppColors.textDark,
                        ),
                      ),
                    ),
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 20,
                      child: Center(
                        child: RedButton(
                          text: 'Lets Get Started!',
                          width: 378,
                          onTap: () => Navigator.of(context).pushReplacement(
                            MaterialPageRoute(
                              builder: (context) =>
                                  ScanOptions(baseUrl: baseUrl),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ));
  }
}
