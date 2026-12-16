import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:moni_on_robot_display/app_colors.dart';
import 'package:moni_on_robot_display/custom widgets/area/area_editor.dart';
import 'package:moni_on_robot_display/custom widgets/area/area_mode_pill.dart';
import 'package:moni_on_robot_display/custom widgets/area/area_status_message.dart';
import 'package:moni_on_robot_display/custom widgets/layout/big_title.dart';
import 'package:moni_on_robot_display/custom widgets/layout/design_canvas.dart';
import 'package:moni_on_robot_display/custom widgets/buttons/red_button.dart';
import 'package:moni_on_robot_display/scanning/cubits/area_select_cubit.dart';
import 'package:moni_on_robot_display/scanning/cubits/area_select_state.dart';
import 'package:moni_on_robot_display/scanning/models/scan_mode.dart';
import 'package:moni_on_robot_display/scanning/screens/scanning_confirmation.dart';
import 'package:moni_on_robot_display/scanning/services/robot_service.dart';

/// "Select specific area": the robot sits in the middle of a metric grid.
/// Drag the corners or sides to shape the area (a rectangle or any polygon),
/// pinch to zoom, then confirm.
class ScanSelectArea extends StatelessWidget {
  /// Address of the robot on the Wi-Fi.
  final String baseUrl;

  const ScanSelectArea({super.key, required this.baseUrl});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AreaSelectCubit(RobotService(baseUrl: baseUrl))..load(),
      child: Scaffold(
        backgroundColor: AppColors.white,
        body: DesignCanvas(
          child: BlocBuilder<AreaSelectCubit, AreaSelectState>(
            builder: (context, state) {
              final AreaSelectCubit cubit = context.read<AreaSelectCubit>();
              final bool ready = state.status == AreaSelectStatus.ready;

              return Stack(
                clipBehavior: Clip.none,
                children: [
                  const Positioned(
                    top: 90,
                    left: -300,
                    right: -300,
                    child: BigTitle('SELECT AREA', fontSize: 120),
                  ),
                  Positioned(
                    left: 60,
                    right: 60,
                    top: 250,
                    child: Text(
                      state.polygonMode
                          ? 'Drag a corner to move it. Drag a side to add a corner. Double-tap a corner to remove it.'
                          : 'Drag a corner or a side to resize. Pinch to zoom.',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.inter(
                        fontSize: 24,
                        fontWeight: FontWeight.w400,
                        color: AppColors.textDark,
                      ),
                    ),
                  ),
                  Positioned(
                    left: 40,
                    right: 40,
                    top: 340,
                    height: 640,
                    child: ready
                        ? const AreaEditor()
                        : AreaStatusMessage(
                            loading: state.status == AreaSelectStatus.loading,
                            message: state.message,
                            onRetry: cubit.load,
                          ),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    top: 1005,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        AreaModePill(
                          text: 'Rectangle',
                          selected: !state.polygonMode,
                          onTap: () => cubit.setPolygonMode(false),
                        ),
                        const SizedBox(width: 16),
                        AreaModePill(
                          text: 'Polygon',
                          selected: state.polygonMode,
                          onTap: () => cubit.setPolygonMode(true),
                        ),
                        const SizedBox(width: 16),
                        AreaModePill(
                          text: 'Reset',
                          selected: false,
                          onTap: cubit.reset,
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    top: 1090,
                    child: Center(
                      child: Opacity(
                        opacity: ready && state.canStart ? 1 : 0.4,
                        child: RedButton(
                          text: 'Confirm Area',
                          width: 378,
                          onTap: ready && state.canStart
                              ? () => Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => ScanningConfirmation(
                                        baseUrl: baseUrl,
                                        mode: ScanMode.specificArea,
                                        polygon: state.worldCorners,
                                      ),
                                    ),
                                  )
                              : null,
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
