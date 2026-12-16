import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:moni_on_robot_display/app_colors.dart';
import 'package:moni_on_robot_display/custom widgets/glow_border/widget/glow_border.dart';

/// A large choice card: a picture, a thin divider, then a title and a short
/// description, on a soft pink gradient.
class DeviationCard extends StatelessWidget {
  final String iconAsset;

  /// Width of the picture file when drawn, and the shift that centres its
  /// drawing: the files have uneven empty borders.
  final double iconWidth;
  final Offset iconShift;
  final String title;
  final String description;

  /// Gradient from the top left to the bottom right corner.
  final List<Color> colors;
  final VoidCallback? onTap;

  const DeviationCard({
    super.key,
    required this.iconAsset,
    required this.iconWidth,
    this.iconShift = Offset.zero,
    required this.title,
    required this.description,
    required this.colors,
    this.onTap,
  });

  static const double height = 264;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: GlowBorder(
        radius: 56,
        child: Container(
          height: height,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: colors,
            ),
            borderRadius: BorderRadius.circular(56),
            boxShadow: [
              BoxShadow(
                color: AppColors.black.withValues(alpha: 0.14),
                blurRadius: 28,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            children: [
              SizedBox(
                width: 260,
                child: OverflowBox(
                  maxWidth: double.infinity,
                  maxHeight: double.infinity,
                  child: Transform.translate(
                    offset: iconShift,
                    child: Image.asset(iconAsset, width: iconWidth),
                  ),
                ),
              ),
              Container(
                  width: 1.5, height: 190, color: const Color(0xFFD9D9D9)),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          title,
                          style: GoogleFonts.inter(
                            fontSize: 44,
                            fontWeight: FontWeight.w800,
                            color: AppColors.black,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        description,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.inter(
                          fontSize: 24,
                          fontWeight: FontWeight.w300,
                          height: 1.3,
                          color: AppColors.textDark,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
