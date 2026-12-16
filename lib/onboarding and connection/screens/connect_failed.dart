import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:moni_on_robot_display/app_colors.dart';
import 'package:moni_on_robot_display/custom widgets/buttons/borderd_button.dart';
import 'package:moni_on_robot_display/custom widgets/layout/design_canvas.dart';
import 'package:moni_on_robot_display/onboarding and connection/cubits/connect_failed_cubit.dart';
import 'package:moni_on_robot_display/painters/floating_dots_painter.dart';

/// Shown when the robot could not be reached. "Try Again" goes back to the
/// previous screen (the Wi-Fi details).
class ConnectFailed extends StatelessWidget {
  static const String defaultMessage =
      'The robot could not be connected. Please check the robot number, '
      'the network, and try again.';

  /// Why it failed, shown under the title.
  final String message;

  const ConnectFailed({super.key, this.message = defaultMessage});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
        create: (_) => ConnectFailedCubit(),
        child: Scaffold(
          backgroundColor: const Color(0xFFF8F6F6),
          body: DesignCanvas(
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                // sketch frame of the robot
                Positioned(
                  left: 62,
                  top: 88,
                  width: 709,
                  child: Image.asset('lib/assets/image 4.png'),
                ),
                // red dotted robot on top of the sketch
                Positioned(
                  left: 48,
                  top: 2,
                  width: 735,
                  child: BlocBuilder<ConnectFailedCubit, double>(
                    builder: (context, float) => Transform.translate(
                      offset: Offset(0, ConnectFailedCubit.bobOffset(float)),
                      child: Image.asset('lib/assets/image 9.png'),
                    ),
                  ),
                ),
                // extra dots floating around the robot
                Positioned.fill(
                  child: IgnorePointer(
                    child: RepaintBoundary(
                      child: BlocBuilder<ConnectFailedCubit, double>(
                        builder: (context, float) => CustomPaint(
                          painter: FloatingDotsPainter(float),
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 119,
                  top: 782,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Connection',
                        style: GoogleFonts.inter(
                          fontSize: 70,
                          fontWeight: FontWeight.w700,
                          height: 1.05,
                          letterSpacing: -1.5,
                          color: const Color(0xFFD90000),
                        ),
                      ),
                      Text(
                        'Unsuccessful',
                        style: GoogleFonts.inter(
                          fontSize: 70,
                          fontWeight: FontWeight.w700,
                          height: 1.05,
                          letterSpacing: -1.5,
                          color: AppColors.black,
                        ),
                      ),
                      const SizedBox(height: 33),
                      Text(
                        'The robot could not be connected. please check the \nrobot number, network, and try again.',
                        style: GoogleFonts.inter(
                          fontSize: 28,
                          fontWeight: FontWeight.w300,
                          height: 1.2,
                          color: const Color(0xFF555555),
                        ),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  left: 115,
                  top: 1083,
                  child: BorderedButton(
                    text: 'Try Again',
                    width: 378,
                    icon: Image.asset('lib/assets/image 5.png', width: 28),
                    onTap: () => Navigator.of(context).pop(),
                  ),
                ),
              ],
            ),
          ),
        ));
  }
}
