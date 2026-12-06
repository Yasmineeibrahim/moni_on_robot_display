import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:moni_on_robot_display/app_colors.dart';
import 'package:moni_on_robot_display/custom widgets/design_canvas.dart';
import 'package:moni_on_robot_display/custom widgets/red_button.dart';
import 'package:moni_on_robot_display/scanning/screens/scanning_confirmation.dart';

/// Shown once the robot has joined the Wi-Fi and is reachable.
class SuccessfulConnect extends StatelessWidget {
  final String baseUrl;

  const SuccessfulConnect({super.key, required this.baseUrl});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
            child: Image.asset('lib/assets/Rectangle 4.png', fit: BoxFit.fill),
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
                // signal rings over the robot's sensor
                Positioned(
                  left: 97,
                  top: 103,
                  width: 800,
                  child: Image.asset('lib/assets/image 2.png'),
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
                          SizedBox(
                            width: 115,
                            height: 70,
                            child: OverflowBox(
                              maxWidth: 115,
                              maxHeight: 115,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  Image.asset('lib/assets/Ellipse 13.png',
                                      width: 115),
                                  Image.asset('lib/assets/image 3.png',
                                      width: 28),
                                ],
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
                              ScanningConfirmation(baseUrl: baseUrl),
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
    );
  }
}
