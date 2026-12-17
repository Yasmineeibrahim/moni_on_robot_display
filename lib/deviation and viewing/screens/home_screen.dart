import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:moni_on_robot_display/app_colors.dart';
import 'package:moni_on_robot_display/camera/screens/camera_view.dart';
import 'package:moni_on_robot_display/custom widgets/layout/big_title.dart';
import 'package:moni_on_robot_display/custom widgets/layout/design_canvas.dart';
import 'package:moni_on_robot_display/custom widgets/model_view/glb_viewer.dart';
import 'package:moni_on_robot_display/custom widgets/model_view/measure_panel.dart';
import 'package:moni_on_robot_display/custom widgets/model_view/model_status_pill.dart';
import 'package:moni_on_robot_display/custom widgets/model_view/scan_model_view.dart';
import 'package:moni_on_robot_display/custom widgets/navigation/bottom_nav_bar.dart';
import 'package:moni_on_robot_display/custom widgets/navigation/model_viewing_bar.dart';
import 'package:moni_on_robot_display/custom widgets/navigation/nav_fab.dart';
import 'package:moni_on_robot_display/custom widgets/navigation/side_options_bar.dart';
import 'package:moni_on_robot_display/custom widgets/orbit_rings/widget/orbit_rings.dart';
import 'package:moni_on_robot_display/custom widgets/top_bar/widget/top_bar.dart';
import 'package:moni_on_robot_display/deviation and viewing/cubits/home_cubit.dart';
import 'package:moni_on_robot_display/deviation and viewing/cubits/home_state.dart';
import 'package:moni_on_robot_display/deviation and viewing/screens/deviation_upload.dart';
import 'package:moni_on_robot_display/projects/screens/projects_screen.dart';
import 'package:moni_on_robot_display/reports/screens/reports_screen.dart';
import 'package:moni_on_robot_display/scanning/models/scan_mode.dart';
import 'package:moni_on_robot_display/scanning/screens/scan_options.dart';
import 'package:moni_on_robot_display/scanning/screens/scanning_confirmation.dart';
import 'package:moni_on_robot_display/settings/screens/settings_list.dart';

class HomeScreen extends StatelessWidget {
  final bool fromScan;
  final String? scanSession;

  const HomeScreen({super.key, this.fromScan = false, this.scanSession});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          HomeCubit(fromScan: fromScan, scanSession: scanSession)..loadOutput(),
      child: Scaffold(
        backgroundColor: AppColors.white,
        body: DesignCanvas(
          child: BlocBuilder<HomeCubit, HomeState>(
            builder: (context, state) {
              final HomeCubit cubit = context.read<HomeCubit>();
              final bool deviation = state.navIndex == 2;
              final bool reports = state.navIndex == 3;
              final bool projects = state.navIndex == 4;
              final bool settings = state.navIndex == HomeState.settingsIndex;
              final bool camera = state.navIndex == HomeState.cameraIndex;

              return Stack(
                clipBehavior: Clip.none,
                children: [
                  if (reports || projects || settings)
                    const Positioned.fill(
                      child: OrbitRings(center: Offset(417, 490)),
                    ),
                  Positioned(
                    top: 105,
                    left: -300,
                    right: -300,
                    child: camera
                        ? const BigTitle('CAMERA', fontSize: 196)
                        : deviation
                            ? const BigTitle('DEVIATION', fontSize: 174)
                            : projects
                                ? const BigTitle('PROJECTS', fontSize: 164)
                                : settings
                                    ? const BigTitle('SETTINGS', fontSize: 164)
                                    : reports
                                        ? const BigTitle('REPORTS',
                                            fontSize: 180)
                                        : BigTitle(
                                            state.navIndex == 0
                                                ? '2D MODEL'
                                                : '3D MODEL',
                                            fontSize: 190,
                                          ),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    top: 30,
                    child: TopBar(
                      profileActive: camera,
                      onProfileTap: () => cubit.selectNav(
                        camera ? 1 : HomeState.cameraIndex,
                      ),
                      onSettingsTap: () =>
                          cubit.selectNav(HomeState.settingsIndex),
                    ),
                  ),
                  if (camera)
                    const Positioned(
                      left: 70,
                      right: 70,
                      top: 300,
                      child: CameraView(),
                    )
                  else if (deviation)
                    const Positioned(
                      left: 75,
                      right: 75,
                      top: 380,
                      child: DeviationUpload(),
                    )
                  else if (reports)
                    const Positioned(
                      left: 0,
                      right: 0,
                      top: 288,
                      bottom: 130,
                      child: Reports(),
                    )
                  else if (projects)
                    const Positioned(
                      left: 0,
                      right: 0,
                      top: 288,
                      bottom: 130,
                      child: Projects(),
                    )
                  else if (settings)
                    const Positioned(
                      left: 0,
                      right: 0,
                      top: 288,
                      bottom: 130,
                      child: Settings(),
                    )
                  else ...[
                    Positioned(
                      left: 107,
                      right: 107,
                      top: 305,
                      child: ModelViewingBar(
                        labels: const [
                          'As Built Scan',
                          'Design (BIM)',
                          'Deviation',
                        ],
                        selected: state.view.index,
                        onSelected: (i) => cubit.showView(ModelView.values[i]),
                      ),
                    ),
                    Positioned(
                      left: 0,
                      right: 0,
                      top: 420,
                      height: 620,
                      child: state.output != null &&
                              state.view == ModelView.asBuilt
                          ? Padding(
                              padding: const EdgeInsets.only(right: 110),
                              child:
                                  state.navIndex == 1 && state.modelPath != null
                                      ? GlbViewer(path: state.modelPath!)
                                      : ScanModelView(
                                          output: state.output!,
                                          threeD: state.navIndex == 1,
                                          showDimensions:
                                              state.tool == ModelTool.measure,
                                        ),
                            )
                          : InteractiveViewer(
                              maxScale: 4,
                              child: Image.asset(
                                'lib/assets/home/3d-floor-plan_image-50@2x.png',
                                fit: BoxFit.contain,
                              ),
                            ),
                    ),
                    if (state.output?.scanName != null &&
                        state.view == ModelView.asBuilt &&
                        state.navIndex == 1)
                      Positioned(
                        left: 40,
                        top: 430,
                        child: ModelStatusPill(
                          ready: state.modelPath != null,
                          progress: state.modelProgress,
                        ),
                      ),
                    if (state.output != null &&
                        state.view == ModelView.asBuilt &&
                        state.tool == ModelTool.measure)
                      Positioned(
                        left: 40,
                        right: 40,
                        top: 960,
                        child: MeasurePanel(output: state.output!),
                      ),
                    Positioned(
                      right: 24,
                      top: 450,
                      child: SideOptionsBar(
                        icons: const [
                          Icons.layers_outlined,
                          Icons.straighten,
                          Icons.flare,
                        ],
                        selected: state.tool.index,
                        onSelected: (i) =>
                            cubit.selectTool(ModelTool.values[i]),
                      ),
                    ),
                  ],
                  if (!camera)
                    Positioned(
                      left: 24,
                      right: 24,
                      top: 1078,
                      child: Row(
                        children: [
                          NavFab(
                            onTap: () async {
                              final String baseUrl = await cubit.robotUrl();
                              if (!context.mounted) return;
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => ScanOptions(baseUrl: baseUrl),
                                ),
                              );
                            },
                            icon: Image.asset(
                              'lib/assets/navigation/nav-scan-add-icon_image-42@2x.png',
                              width: 44,
                              height: 44,
                              color: AppColors.red,
                            ),
                          ),
                          const SizedBox(width: 18),
                          Expanded(
                            child: BottomNavBar(
                              selected: state.navIndex,
                              onSelected: cubit.selectNav,
                            ),
                          ),
                          const SizedBox(width: 18),
                          NavFab(
                            onTap: () async {
                              final String baseUrl = await cubit.robotUrl();
                              if (!context.mounted) return;
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => ScanningConfirmation(
                                    baseUrl: baseUrl,
                                    mode: ScanMode.wholeArea,
                                    newMap: false,
                                  ),
                                ),
                              );
                            },
                            icon: const Icon(
                              Icons.refresh_rounded,
                              size: 40,
                              color: AppColors.textDark,
                            ),
                          ),
                        ],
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
