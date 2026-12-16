import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:moni_on_robot_display/app_colors.dart';
import 'package:moni_on_robot_display/custom widgets/cards/list_option.dart';
import 'package:moni_on_robot_display/custom widgets/floating/widget/floating_image.dart';

class Reports extends StatelessWidget {
  const Reports({super.key});

  static const List<(String, String)> _reports = [
    ('ROOM 1', 'Scan Date: 23/11/2026'),
    ('ROOM 2', 'Scan Date: 23/11/2026'),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const FloatingImage(
          asset: 'lib/assets/reports-illustration_image-61@2x.png',
          width: 440,
        ),
        const SizedBox(height: 6),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 72),
          child: Row(
            children: [
              Text(
                'Recent Reports',
                style: GoogleFonts.inter(
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textDark,
                ),
              ),
              const Spacer(),
              Text(
                '${_reports.length} rooms',
                style: GoogleFonts.inter(
                  fontSize: 20,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF6B6B6B),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(60, 14, 60, 30),
            itemCount: _reports.length,
            separatorBuilder: (context, index) => const SizedBox(height: 24),
            itemBuilder: (context, index) => ListOption(
              iconAsset: 'lib/assets/nav-chart-icon_image-44@2x.png',
              title: _reports[index].$1,
              subtitle: _reports[index].$2,
            ),
          ),
        ),
      ],
    );
  }
}
