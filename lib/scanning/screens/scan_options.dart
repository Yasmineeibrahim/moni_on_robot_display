import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:moni_on_robot_display/app_colors.dart';
import 'package:moni_on_robot_display/custom widgets/big_title.dart';
import 'package:moni_on_robot_display/custom widgets/bottom_selected.dart';
import 'package:moni_on_robot_display/custom widgets/button_unselected.dart';
import 'package:moni_on_robot_display/custom widgets/design_canvas.dart';
import 'package:moni_on_robot_display/custom widgets/top_bar.dart';

enum ScanMode { specificArea, wholeArea }

/// Lets the user choose between scanning chosen rooms or the whole floor.
/// The picked option shows as the selected (pink) button and its floor plan.
class ScanOptions extends StatefulWidget {
  const ScanOptions({super.key});

  @override
  State<ScanOptions> createState() => _ScanOptionsState();
}

class _ScanOptionsState extends State<ScanOptions> {
  ScanMode mode = ScanMode.specificArea;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: DesignCanvas(
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            const Positioned(
              top: 80,
              left: -300,
              right: -300,
              child: BigTitle('SCAN', fontSize: 320),
            ),
            Positioned(
              left: 0,
              right: 0,
              top: 375,
              child: Text(
                'How would you like to scan?',
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  fontSize: 36,
                  fontWeight: FontWeight.w400,
                  color: AppColors.textDark,
                ),
              ),
            ),
            // floor plan that matches the selected option
            Positioned(
              left: 37,
              right: 37,
              top: 410,
              height: 420,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 400),
                child: Image.asset(
                  mode == ScanMode.specificArea
                      ? 'lib/assets/image 11.png'
                      : 'lib/assets/image 16.png',
                  key: ValueKey(mode),
                  fit: BoxFit.contain,
                ),
              ),
            ),
            Positioned(
              left: 80,
              right: 80,
              top: 980,
              child: Column(
                children: [
                  _option(
                    ScanMode.specificArea,
                    'Select Specific Area',
                    'lib/assets/scan-layers-icon.png',
                  ),
                  const SizedBox(height: 24),
                  _option(
                    ScanMode.wholeArea,
                    'Explore The Whole Area',
                    'lib/assets/scan-area-icon.png',
                  ),
                ],
              ),
            ),
            const Positioned(left: 0, right: 0, top: 24, child: TopBar()),
          ],
        ),
      ),
    );
  }

  Widget _option(ScanMode value, String text, String icon) {
    void select() => setState(() => mode = value);
    return mode == value
        ? BottomSelected(text: text, iconAsset: icon, onTap: select)
        : ButtonUnselected(text: text, iconAsset: icon, onTap: select);
  }
}
