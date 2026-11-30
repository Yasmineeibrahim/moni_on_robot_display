import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:moni_on_robot_display/app_colors.dart';
import 'package:moni_on_robot_display/custom widgets/code_input.dart';
import 'package:moni_on_robot_display/custom widgets/red_button.dart';

class ConnectScreen extends StatefulWidget {
  const ConnectScreen({super.key});

  static const int idLength = 5;

  // size of the Figma frame; everything below is laid out in these pixels
  // and then scaled to fit the real screen
  static const double designWidth = 834;
  static const double designHeight = 1194;

  @override
  State<ConnectScreen> createState() => _ConnectScreenState();
}

class _ConnectScreenState extends State<ConnectScreen> {
  String robotId = '';

  void connect() {
    if (robotId.length < ConnectScreen.idLength) return;
    FocusScope.of(context).unfocus();
    // TODO: connect to robot [robotId], then go to success / failed screen
  }

  // the screen exactly as in Figma (834 x 1194)
  Widget design() {
    return SizedBox(
      width: ConnectScreen.designWidth,
      height: ConnectScreen.designHeight,
      child: Stack(
        // let "CONNECT" run to the real screen edges if the screen is wider
        clipBehavior: Clip.none,
        children: [
          // big "CONNECT" title, wider than the screen
          Positioned(
            top: 37,
            left: -286,
            right: -314,
            child: Text(
              'CONNECT',
              textAlign: TextAlign.center,
              maxLines: 1,
              softWrap: false,
              style: GoogleFonts.inter(
                fontSize: 204,
                fontWeight: FontWeight.w800,
                height: 1,
                letterSpacing: -5,
                color: AppColors.black.withValues(alpha: 0.6),
              ),
            ),
          ),

          // robot
          Positioned(
            left: -490,
            top: 177,
            width: 1163,
            child: Image.asset('lib/assets/connect-image-2.png'),
          ),

          // ID label + "Robot ID: #XXXX" callout
          Positioned(
            left: 426,
            top: 267,
            width: 619,
            child: Image.asset('lib/assets/connect-image-1.png'),
          ),

          // text + input + button
          Positioned(
            left: 0,
            right: 0,
            bottom: 22,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Enter Your Robot Number',
                  style: GoogleFonts.inter(
                    fontSize: 48,
                    fontWeight: FontWeight.w700,
                    height: 1.2,
                    color: AppColors.black,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 12, bottom: 40),
                  child: Text(
                    'Enter the ID number located at the back of the robot',
                    style: GoogleFonts.inter(
                      fontSize: 26,
                      fontWeight: FontWeight.w300,
                      height: 1.2,
                      color: AppColors.textDark,
                    ),
                  ),
                ),
                CodeInput(
                  length: ConnectScreen.idLength,
                  onChanged: (value) => setState(() => robotId = value),
                ),
                const SizedBox(height: 77),
                RedButton(text: 'Connect →', width: 378, onTap: connect),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // when the keyboard is open, push the whole screen up so the
    // input and button stay visible above it
    final double keyboard = MediaQuery.viewInsetsOf(context).bottom;

    return Scaffold(
      backgroundColor: AppColors.white,
      resizeToAvoidBottomInset: false,
      body: GestureDetector(
        // tap outside the input to close the keyboard
        onTap: () => FocusScope.of(context).unfocus(),
        child: Transform.translate(
          offset: Offset(0, -keyboard),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // pink glow, top right (covers the whole screen)
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: Alignment(1, -1),
                    radius: 0.75,
                    colors: [Color(0x40E3141B), Color(0x00E3141B)],
                  ),
                ),
              ),
              // pink glow, bottom left
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: Alignment(-1, 0.6),
                    radius: 0.6,
                    colors: [Color(0x1CE3141B), Color(0x00E3141B)],
                  ),
                ),
              ),

              // the Figma frame, scaled to fit between the status bar
              // and the navigation bar without changing its proportions
              SafeArea(
                child: FittedBox(
                  fit: BoxFit.contain,
                  child: design(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
