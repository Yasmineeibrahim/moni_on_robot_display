import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:moni_on_robot_display/app_colors.dart';

/// Shown in place of the area editor while the robot's position loads, or
/// when it could not be loaded (tap to try again).
class AreaStatusMessage extends StatelessWidget {
  final bool loading;
  final VoidCallback onRetry;

  const AreaStatusMessage({
    super.key,
    required this.loading,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: loading ? null : onRetry,
      child: Container(
        alignment: Alignment.center,
        padding: const EdgeInsets.all(40),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.borderGrey, width: 2),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Text(
          loading
              ? 'Connecting to the robot...'
              : 'Could not reach the robot. Is the iPad on the same Wi-Fi as the robot? Tap to try again.',
          textAlign: TextAlign.center,
          style: GoogleFonts.inter(
            fontSize: 26,
            fontWeight: FontWeight.w300,
            color: loading ? AppColors.textDark : AppColors.red,
          ),
        ),
      ),
    );
  }
}
