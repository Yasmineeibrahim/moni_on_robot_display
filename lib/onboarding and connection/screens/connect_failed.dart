import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:moni_on_robot_display/app_colors.dart';
import 'package:moni_on_robot_display/custom widgets/borderd_button.dart';
import 'package:moni_on_robot_display/custom widgets/design_canvas.dart';

/// Shown when the robot could not be reached. "Try Again" goes back to the
/// previous screen (the Wi-Fi details).
class ConnectFailed extends StatelessWidget {
  const ConnectFailed({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
              child: Image.asset('lib/assets/image 9.png'),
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
    );
  }
}
