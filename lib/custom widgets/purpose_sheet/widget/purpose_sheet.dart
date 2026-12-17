import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:moni_on_robot_display/app_colors.dart';
import 'package:moni_on_robot_display/custom widgets/purpose_sheet/cubit/purpose_sheet_cubit.dart';
import 'package:moni_on_robot_display/custom widgets/purpose_sheet/widget/purpose_card.dart';
import 'package:moni_on_robot_display/scanning/models/scan_purpose.dart';

class PurposeSheet extends StatelessWidget {
  final bool wholeArea;

  const PurposeSheet({super.key, required this.wholeArea});

  static Future<ScanPurpose?> show(
    BuildContext context, {
    required bool wholeArea,
  }) {
    return showGeneralDialog<ScanPurpose>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Close',
      barrierColor: AppColors.black.withValues(alpha: 0.45),
      transitionDuration: const Duration(milliseconds: 420),
      pageBuilder: (context, a, b) => PurposeSheet(wholeArea: wholeArea),
      transitionBuilder: (context, animation, _, child) => SlideTransition(
        position: Tween(begin: const Offset(0, 1), end: Offset.zero).animate(
          CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
            reverseCurve: Curves.easeInCubic,
          ),
        ),
        child: FadeTransition(opacity: animation, child: child),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => PurposeSheetCubit(),
      child: Align(
        alignment: Alignment.bottomCenter,
        child: FittedBox(
          fit: BoxFit.fitWidth,
          child: SizedBox(
            width: 834,
            child: Material(
              color: AppColors.white,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(64),
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(48, 22, 48, 48),
                child: BlocBuilder<PurposeSheetCubit, double>(
                  builder: (context, value) => Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 90,
                        height: 8,
                        decoration: BoxDecoration(
                          color: const Color(0xFFD9D9D9),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(height: 34),
                      Text(
                        'What should the robot do?',
                        style: GoogleFonts.inter(
                          fontSize: 40,
                          fontWeight: FontWeight.w800,
                          color: AppColors.black,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        wholeArea ? 'Whole floor' : 'Specific area',
                        style: GoogleFonts.inter(
                          fontSize: 24,
                          fontWeight: FontWeight.w500,
                          color: AppColors.red,
                        ),
                      ),
                      const SizedBox(height: 30),
                      _reveal(
                        value,
                        0,
                        PurposeCard(
                          icon: Icons.explore_outlined,
                          title: 'Explore Only',
                          description: 'Builds the map. No 3D pictures.',
                          onTap: () => Navigator.of(context)
                              .pop(ScanPurpose.exploreOnly),
                        ),
                      ),
                      const SizedBox(height: 24),
                      _reveal(
                        value,
                        1,
                        PurposeCard(
                          icon: Icons.view_in_ar_outlined,
                          title: 'Scan & Explore',
                          description:
                              'Builds the map and records 3D pictures.',
                          unavailable: wholeArea
                              ? 'Choose a specific area to scan it in 3D.'
                              : null,
                          onTap: () => Navigator.of(context)
                              .pop(ScanPurpose.scanAndExplore),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _reveal(double value, int index, Widget child) {
    final double progress = PurposeSheetCubit.reveal(value, index);
    return Opacity(
      opacity: progress.clamp(0.0, 1.0),
      child: Transform.translate(
        offset: Offset(0, (1 - progress) * 90),
        child: child,
      ),
    );
  }
}
