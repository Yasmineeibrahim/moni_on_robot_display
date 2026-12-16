import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:moni_on_robot_display/app_colors.dart';

class CameraFeed extends StatelessWidget {
  final Uint8List frame;

  const CameraFeed({super.key, required this.frame});

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.memory(frame, fit: BoxFit.cover, gaplessPlayback: true),
        Positioned(
          left: 0,
          top: 0,
          child: Container(
            padding: const EdgeInsets.fromLTRB(32, 14, 30, 14),
            decoration: const BoxDecoration(
              color: Color(0x99000000),
              borderRadius: BorderRadius.only(
                bottomRight: Radius.circular(40),
              ),
            ),
            child: Row(
              children: [
                const Icon(Icons.circle, size: 34, color: AppColors.red),
                const SizedBox(width: 12),
                Text(
                  'LIVE',
                  style: GoogleFonts.inter(
                    fontSize: 40,
                    fontWeight: FontWeight.w800,
                    color: AppColors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
