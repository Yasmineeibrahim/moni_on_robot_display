import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:moni_on_robot_display/app_colors.dart';
import 'package:moni_on_robot_display/custom widgets/loading_rings/widget/loading_rings.dart';

class LoadingView extends StatelessWidget {
  /// Line under the big title.
  final String message;

  /// Smaller line under [message] (optional).
  final String hint;

  const LoadingView({
    super.key,
    this.message = 'Connecting you...',
    this.hint = '',
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: Stack(
        clipBehavior: Clip.none,
        children: [
          // red glow top right
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment(1, -1),
                  radius: 0.9,
                  colors: [Color(0x33E3141B), Color(0x00E3141B)],
                ),
              ),
            ),
          ),

          // red glow left
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment(-1, 0.1),
                  radius: 0.7,
                  colors: [Color(0x26E3141B), Color(0x00E3141B)],
                ),
              ),
            ),
          ),

          // rings + robot
          const Positioned(
            top: 160,
            left: 0,
            right: 0,
            child: Center(child: LoadingRings()),
          ),

          // big LOADING title (wider than the screen on purpose)
          Positioned(
            top: 790,
            left: -300,
            right: -300,
            child: Text(
              'LOADING',
              textAlign: TextAlign.center,
              maxLines: 1,
              softWrap: false,
              style: GoogleFonts.inter(
                fontSize: 204,
                fontWeight: FontWeight.w900,
                height: 1,
                letterSpacing: -5,
                color: AppColors.black.withValues(alpha: 0.6),
              ),
            ),
          ),

          Positioned(
            top: 1000,
            left: 0,
            right: 0,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 60),
              // one line: shrinks instead of wrapping onto a second line
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  message,
                  maxLines: 1,
                  softWrap: false,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.inter(
                    fontSize: 32,
                    fontWeight: FontWeight.w300,
                    letterSpacing: 1,
                    color: AppColors.textDark,
                  ),
                ),
              ),
            ),
          ),

          if (hint.isNotEmpty)
            Positioned(
              top: 1062,
              left: 0,
              right: 0,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 60),
                child: Text(
                  hint,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.inter(
                    fontSize: 22,
                    fontWeight: FontWeight.w300,
                    height: 1.2,
                    color: AppColors.textDark,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
