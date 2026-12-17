import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:moni_on_robot_display/app_colors.dart';

class PurposeCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final String? unavailable;
  final VoidCallback onTap;

  const PurposeCard({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
    required this.onTap,
    this.unavailable,
  });

  @override
  Widget build(BuildContext context) {
    final bool enabled = unavailable == null;

    return Opacity(
      opacity: enabled ? 1 : 0.5,
      child: GestureDetector(
        onTap: enabled ? onTap : null,
        child: Container(
          padding: const EdgeInsets.all(26),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(40),
            border: Border.all(color: const Color(0xFFE6E6EA), width: 1.5),
            boxShadow: [
              BoxShadow(
                color: AppColors.black.withValues(alpha: 0.10),
                blurRadius: 22,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  gradient: enabled
                      ? const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [AppColors.red, AppColors.darkRed],
                        )
                      : null,
                  color: enabled ? null : const Color(0xFFE4E4E4),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Icon(icon, size: 52, color: AppColors.white),
              ),
              const SizedBox(width: 26),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.inter(
                        fontSize: 34,
                        fontWeight: FontWeight.w800,
                        color: AppColors.black,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      unavailable ?? description,
                      style: GoogleFonts.inter(
                        fontSize: 22,
                        fontWeight: FontWeight.w400,
                        height: 1.25,
                        color: enabled
                            ? const Color(0xFF6B6B6B)
                            : AppColors.red,
                      ),
                    ),
                  ],
                ),
              ),
              if (enabled)
                const Icon(
                  Icons.chevron_right_rounded,
                  size: 48,
                  color: AppColors.black,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
