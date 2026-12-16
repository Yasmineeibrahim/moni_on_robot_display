import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:moni_on_robot_display/app_colors.dart';
import 'package:moni_on_robot_display/custom widgets/layout/big_title.dart';
import 'package:moni_on_robot_display/custom widgets/layout/design_canvas.dart';
import 'package:moni_on_robot_display/custom widgets/navigation/bottom_nav_bar.dart';
import 'package:moni_on_robot_display/custom widgets/navigation/model_viewing_bar.dart';
import 'package:moni_on_robot_display/custom widgets/navigation/nav_fab.dart';
import 'package:moni_on_robot_display/custom widgets/navigation/side_options_bar.dart';
import 'package:moni_on_robot_display/custom widgets/top_bar/widget/top_bar.dart';
import 'package:moni_on_robot_display/deviation and viewing/cubits/model_3d_cubit.dart';
import 'package:moni_on_robot_display/deviation and viewing/cubits/model_3d_state.dart';
import 'package:moni_on_robot_display/settings/screens/settings_screen.dart';

/// The 3D model home screen: as-built scan, design (BIM) or deviation.
class Model3dScreen extends StatelessWidget {
  const Model3dScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => Model3dCubit(),
      child: Scaffold(
        backgroundColor: AppColors.white,
        body: DesignCanvas(
          child: BlocBuilder<Model3dCubit, Model3dState>(
            builder: (context, state) {
              final Model3dCubit cubit = context.read<Model3dCubit>();

              return Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    top: 105,
                    left: -300,
                    right: -300,
                    child: BigTitle(
                      // the 2D item of the bottom bar shows the same screen
                      state.navIndex == 0 ? '2D MODEL' : '3D MODEL',
                      fontSize: 190,
                    ),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    top: 30,
                    child: TopBar(
                      onSettingsTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const SettingsScreen(),
                        ),
                      ),
                    ),
                  ),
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
                    child: InteractiveViewer(
                      maxScale: 4,
                      child: Image.asset(
                        'lib/assets/3d-floor-plan_image-50@2x.png',
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                  Positioned(
                    right: 24,
                    top: 450,
                    child: SideOptionsBar(
                      icons: const [
                        Icons.layers_outlined,
                        Icons.straighten,
                      ],
                      selected: state.tool.index,
                      onSelected: (i) => cubit.selectTool(ModelTool.values[i]),
                    ),
                  ),
                  Positioned(
                    left: 24,
                    right: 24,
                    top: 1078,
                    child: Row(
                      children: [
                        NavFab(
                          icon: Image.asset(
                            'lib/assets/nav-scan-add-icon_image-42@2x.png',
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
                        const NavFab(
                          icon: Icon(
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
