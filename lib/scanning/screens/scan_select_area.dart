import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:moni_on_robot_display/app_colors.dart';
import 'package:moni_on_robot_display/custom widgets/big_title.dart';
import 'package:moni_on_robot_display/custom widgets/borderd_button.dart';
import 'package:moni_on_robot_display/custom widgets/design_canvas.dart';
import 'package:moni_on_robot_display/custom widgets/red_button.dart';
import 'package:moni_on_robot_display/painters/area_polygon_painter.dart';
import 'package:moni_on_robot_display/scanning/cubits/area_select_cubit.dart';
import 'package:moni_on_robot_display/scanning/cubits/area_select_state.dart';
import 'package:moni_on_robot_display/scanning/models/scan_mode.dart';
import 'package:moni_on_robot_display/scanning/screens/scanning_confirmation.dart';
import 'package:moni_on_robot_display/scanning/services/robot_service.dart';

/// "Select specific area": tap the corners of the area on the robot's map
/// (pinch to zoom), then continue to the scan screen.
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
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              const Positioned(
                top: 60,
                left: -300,
                right: -300,
                child: BigTitle('AREA', fontSize: 320),
              ),
              Positioned(
                left: 0,
                right: 0,
                top: 380,
                child: Text(
                  'Tap the corners of the area to scan',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.inter(
                    fontSize: 32,
                    fontWeight: FontWeight.w400,
                    color: AppColors.textDark,
                  ),
                ),
              ),
              Positioned(
                left: 60,
                right: 60,
                top: 450,
                height: 540,
                child: BlocBuilder<AreaSelectCubit, AreaSelectState>(
                  builder: (context, state) => _MapBox(state: state),
                ),
              ),
              Positioned(
                left: 60,
                right: 60,
                top: 1020,
                child: BlocBuilder<AreaSelectCubit, AreaSelectState>(
                  builder: (context, state) {
                    final AreaSelectCubit cubit =
                        context.read<AreaSelectCubit>();
                    return Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            BorderedButton(text: 'Undo', onTap: cubit.undo),
                            const SizedBox(width: 24),
                            BorderedButton(text: 'Clear', onTap: cubit.clear),
                          ],
                        ),
                        const SizedBox(height: 24),
                        Opacity(
                          opacity: state.canStart ? 1 : 0.4,
                          child: RedButton(
                            text: 'Start →',
                            width: 378,
                            onTap: state.canStart
                                ? () => Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) => ScanningConfirmation(
                                          baseUrl: baseUrl,
                                          mode: ScanMode.specificArea,
                                          polygon: state.corners,
                                        ),
                                      ),
                                    )
                                : null,
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The map picture with the drawn corners, or a message while it loads.
class _MapBox extends StatelessWidget {
  final AreaSelectState state;

  const _MapBox({required this.state});

  @override
  Widget build(BuildContext context) {
    final map = state.map;
    final image = state.image;

    if (state.status == AreaSelectStatus.ready &&
        map != null &&
        image != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.borderGrey, width: 2),
            borderRadius: BorderRadius.circular(18),
          ),
          child: InteractiveViewer(
            maxScale: 8,
            child: FittedBox(
              child: GestureDetector(
                onTapUp: (details) => context
                    .read<AreaSelectCubit>()
                    .tapped(details.localPosition),
                child: SizedBox(
                  width: map.width.toDouble(),
                  height: map.height.toDouble(),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.memory(image,
                          fit: BoxFit.fill, gaplessPlayback: true),
                      CustomPaint(
                        painter: AreaPolygonPainter(
                          map: map,
                          corners: state.corners,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    final bool loading = state.status == AreaSelectStatus.loading;
    return GestureDetector(
      onTap: loading ? null : context.read<AreaSelectCubit>().load,
      child: Container(
        alignment: Alignment.center,
        padding: const EdgeInsets.all(40),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.borderGrey, width: 2),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Text(
          loading
              ? 'Loading the map...'
              : 'Could not load the map. Is the iPad on the same Wi-Fi as the robot? Tap to try again.',
          textAlign: TextAlign.center,
          style: GoogleFonts.inter(
            fontSize: 26,
            fontWeight: FontWeight.w300,
            color: loading ? AppColors.textDark : AppColors.red,
          ),
        ),
      ),
    );
  }
}
