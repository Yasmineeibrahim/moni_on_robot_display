import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:moni_on_robot_display/app_colors.dart';
import 'package:moni_on_robot_display/custom widgets/big_title.dart';
import 'package:moni_on_robot_display/custom widgets/design_canvas.dart';
import 'package:moni_on_robot_display/custom widgets/fading_image.dart';
import 'package:moni_on_robot_display/custom widgets/record_button.dart';
import 'package:moni_on_robot_display/custom widgets/top_bar.dart';

class ScanningConfirmation extends StatelessWidget {
  const ScanningConfirmation({super.key});

  @override
  Widget build(BuildContext context) {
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
                  const RecordButton(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
