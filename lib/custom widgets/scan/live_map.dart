import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:moni_on_robot_display/app_colors.dart';
import 'package:moni_on_robot_display/painters/robot_pose_painter.dart';
import 'package:moni_on_robot_display/scanning/cubits/scan_bloc.dart';
import 'package:moni_on_robot_display/scanning/cubits/scan_state.dart';

/// The map the robot is drawing right now (from the robot's API), with the
/// robot's position on it.
class LiveMap extends StatelessWidget {
  const LiveMap({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ScanBloc, ScanState>(
      buildWhen: (a, b) =>
          a.mapImage != b.mapImage ||
          a.progress.pose != b.progress.pose ||
          a.progress.yaw != b.progress.yaw,
      builder: (context, state) {
        final image = state.mapImage;
        final map = state.mapInfo;
        if (image == null || map == null) {
          return Center(
            child: Text(
              'Waiting for the map...',
              style: GoogleFonts.inter(
                fontSize: 26,
                fontWeight: FontWeight.w300,
                color: AppColors.textDark,
              ),
            ),
          );
        }
        return InteractiveViewer(
          maxScale: 6,
          child: FittedBox(
            child: SizedBox(
              width: map.width.toDouble(),
              height: map.height.toDouble(),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.memory(image, fit: BoxFit.fill, gaplessPlayback: true),
                  CustomPaint(
                    painter: RobotPosePainter(
                      map: map,
                      pose: state.progress.pose,
                      yaw: state.progress.yaw,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
