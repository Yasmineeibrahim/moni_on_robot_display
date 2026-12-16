import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:moni_on_robot_display/app_colors.dart';

class DangerBar extends StatelessWidget {
  static const int _segments = 8;

  final IconData icon;
  final String label;
  final int? percent;

  const DangerBar({
    super.key,
    required this.icon,
    required this.label,
    required this.percent,
  });

  static const double height = 56;

  @override
  Widget build(BuildContext context) {
    final int value = percent ?? 0;
    final Color color = value >= 80
        ? const Color(0xFF1FE01F)
        : value >= 50
            ? const Color(0xFFF2A900)
            : AppColors.red;

    return SizedBox(
      height: height,
      child: Row(
        children: [
          Icon(icon, size: 36, color: AppColors.black),
          const SizedBox(width: 16),
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 24,
                fontWeight: FontWeight.w600,
                color: AppColors.black,
              ),
            ),
          ),
          const SizedBox(width: 24),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox(
                height: 20,
                child: Row(
                  children: [
                    for (int i = 0; i < _segments; i++) ...[
                      if (i > 0) const SizedBox(width: 3),
                      Expanded(
                        child: ColoredBox(
                          color: const Color(0xFFE4E4E4),
                          child: FractionallySizedBox(
                            alignment: Alignment.centerLeft,
                            widthFactor:
                                (value / 100 * _segments - i).clamp(0.0, 1.0),
                            heightFactor: 1,
                            child: ColoredBox(color: color),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
          SizedBox(
            width: 120,
            child: Text(
              percent == null ? 'N/A' : '$percent%',
              textAlign: TextAlign.right,
              style: GoogleFonts.inter(
                fontSize: 28,
                fontWeight: FontWeight.w800,
                color: AppColors.black,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
