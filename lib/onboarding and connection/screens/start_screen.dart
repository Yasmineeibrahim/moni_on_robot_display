import 'package:flutter/material.dart';
import 'package:moni_on_robot_display/app_colors.dart';
import 'package:moni_on_robot_display/custom widgets/borderd_button.dart';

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

          // robot
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Image.asset('lib/assets/robot-image-3.png', width: 808),
          ),

          // red gauge arc
          Padding(
            padding: const EdgeInsets.only(left: 65),
            child: Image.asset('lib/assets/robot-image-1.png', width: 690),
          ),

          // red rings above the sensor
          Padding(
            padding: const EdgeInsets.only(left: 271),
            child: Image.asset('lib/assets/robot-image-2.png', width: 443),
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
                          colors: [AppColors.red, AppColors.black],
                        ).createShader(bounds),
                        child: const Text(
                          '360°',
                          style: TextStyle(
                            fontSize: 76,
                            fontWeight: FontWeight.w800,
                            height: 1,
                            color: AppColors.white,
                          ),
                        ),
                      ),
                      const Text(
                        'Site Intelligence',
                        style: TextStyle(
                          fontSize: 40,
                          fontWeight: FontWeight.w700,
                          height: 1.1,
                          color: AppColors.black,
                        ),
                      ),
                      const Padding(
                        padding: EdgeInsets.fromLTRB(100, 12, 100, 28),
                        child: Text(
                          'Autonomous scanning, model validation, and site inspection.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 24,
                            color: AppColors.textDark,
                          ),
                        ),
                      ),
                      BorderedButton(
                        text: 'Ready When You Are →',
                        onTap: () {},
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
