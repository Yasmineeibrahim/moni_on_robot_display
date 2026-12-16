import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:moni_on_robot_display/app_colors.dart';
import 'package:moni_on_robot_display/custom widgets/cards/list_option.dart';
import 'package:moni_on_robot_display/custom widgets/floating/widget/floating_image.dart';

class IllustratedList extends StatelessWidget {
  final String image;
  final double imageWidth;
  final String heading;
  final String count;
  final List<(String, String)> items;

  const IllustratedList({
    super.key,
    required this.image,
    required this.imageWidth,
    required this.heading,
    required this.count,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 390,
          child: Center(
            child: FloatingImage(
              key: ValueKey(image),
              asset: image,
              width: imageWidth,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 72),
          child: Row(
            children: [
              Text(
                heading,
                style: GoogleFonts.inter(
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textDark,
                ),
              ),
              const Spacer(),
              Text(
                count,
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
            itemCount: items.length,
            separatorBuilder: (context, index) => const SizedBox(height: 24),
            itemBuilder: (context, index) => ListOption(
              iconAsset: 'lib/assets/navigation/nav-chart-icon_image-44@2x.png',
              title: items[index].$1,
              subtitle: items[index].$2,
            ),
          ),
        ),
      ],
    );
  }
}
