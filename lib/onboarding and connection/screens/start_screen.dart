import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:moni_on_robot_display/app_colors.dart';
import 'package:moni_on_robot_display/custom widgets/borderd_button.dart';
import 'package:moni_on_robot_display/custom widgets/lidar_rings.dart';
import 'package:moni_on_robot_display/custom widgets/live_gauge.dart';
import 'package:moni_on_robot_display/onboarding and connection/screens/connect_screen.dart';

class StartScreen extends StatelessWidget {
  const StartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: Stack(
        children: [
          // logo image behind the robot (full width)
          Padding(
            padding: const EdgeInsets.only(top: 318),
            child: Image.asset(
              'lib/assets/moni-wordmark.png',
              width: double.infinity,
              fit: BoxFit.fitWidth,
            ),
          ),

          // animated red rings (behind the robot so they rise from behind the lidar)
          const Padding(
            padding: EdgeInsets.only(left: 300, top: 100),
            child: LidarRings(),
          ),

          // robot
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Image.asset('lib/assets/robot-image-3.png', width: 808),
          ),

          // animated red gauge (ticks + arc)
          const Padding(
            padding: EdgeInsets.only(left: 100, top: 80),
            child: LiveGauge(),
          ),

          // bottom fade + text + button
          Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Container(
                width: double.infinity,
                height: 553,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      AppColors.fadeStart,
                      AppColors.fadeMid,
                      AppColors.fadeEnd,
                    ],
                    stops: [0.17, 0.52, 0.86],
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 20),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      ShaderMask(
                        shaderCallback: (bounds) => const LinearGradient(
                          begin: Alignment.centerRight,
                          end: Alignment.centerLeft,
                          colors: [AppColors.red, AppColors.black],
                        ).createShader(bounds),
                        child: Text(
                          '360°',
                          style: GoogleFonts.inter(
                            fontSize: 80,
                            fontWeight: FontWeight.bold,
                            height: 1,
                            color: AppColors.white,
                          ),
                        ),
                      ),
                      Text(
                        'Site Intelligence',
                        style: GoogleFonts.inter(
                          fontSize: 50,
                          fontWeight: FontWeight.w800,
                          height: 1.1,
                          color: AppColors.black,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(100, 12, 100, 28),
                        child: Text(
                          'Autonomous scanning, model validation, and site inspection.',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.inter(
                            fontSize: 24,
                            fontWeight: FontWeight.w300,
                            color: AppColors.textDark,
                          ),
                        ),
                      ),
                      BorderedButton(
                        text: 'Ready When You Are →',
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => const ConnectScreen(),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
