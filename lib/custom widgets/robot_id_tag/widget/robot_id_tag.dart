import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:moni_on_robot_display/app_colors.dart';
import 'package:moni_on_robot_display/custom widgets/robot_id_tag/cubit/robot_id_tag_cubit.dart';
import 'package:moni_on_robot_display/custom widgets/robot_id_tag/cubit/robot_id_tag_state.dart';
import 'package:moni_on_robot_display/painters/tag_painter.dart';

class RobotIdTag extends StatelessWidget {
  final String id;

  const RobotIdTag({super.key, this.id = 'XXXX'});

  static const double width = 360;
  static const double height = 170;
  static const Rect bubble = Rect.fromLTWH(123, 22, 215, 58);

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => RobotIdTagCubit(),
      child: RepaintBoundary(
        child: SizedBox(
          width: width,
          height: height,
          child: BlocBuilder<RobotIdTagCubit, RobotIdTagState>(
            builder: (context, state) {
              return Stack(
                clipBehavior: Clip.none,
                children: [
                  CustomPaint(
                    size: const Size(width, height),
                    painter: TagPainter(
                      beam: state.beam,
                      labelGlow: state.labelGlow,
                      scan: state.scan,
                      pulse: state.pulse,
                    ),
                  ),
                  Positioned.fromRect(
                    rect: bubble,
                    child: Opacity(
                      opacity: state.bubbleOpacity,
                      child: Transform.scale(
                        scale: state.bubbleScale,
                        alignment: Alignment.bottomLeft,
                        child: Container(
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFEDEC),
                            border: Border.all(
                              color: const Color(0xFFFD4B50),
                              width: 2,
                            ),
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.red
                                    .withValues(alpha: 0.4 + 0.3 * state.flash),
                                blurRadius: 14 + 8 * state.flash,
                                spreadRadius: 1,
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Robot ID: #',
                                style: GoogleFonts.inter(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.black,
                                ),
                              ),
                              for (int i = 0; i < id.length; i++)
                                SizedBox(
                                  width: 14,
                                  child: Text(
                                    state.idChar(id, i),
                                    textAlign: TextAlign.center,
                                    style: GoogleFonts.inter(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.black,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
