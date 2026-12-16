import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:moni_on_robot_display/app_colors.dart';
import 'package:moni_on_robot_display/custom widgets/layout/big_title.dart';
import 'package:moni_on_robot_display/custom widgets/layout/design_canvas.dart';
import 'package:moni_on_robot_display/custom widgets/wifi/wifi_network_tile.dart';
import 'package:moni_on_robot_display/models/wifi_network.dart';
import 'package:moni_on_robot_display/onboarding and connection/cubits/wifi_setup_cubit.dart';
import 'package:moni_on_robot_display/onboarding and connection/cubits/wifi_setup_state.dart';

/// Step 4: the Wi-Fi networks the robot can see. Pull down to read them again.
class WifiNetworksView extends StatelessWidget {
  const WifiNetworksView({super.key});

  @override
  Widget build(BuildContext context) {
    final WifiSetupCubit cubit = context.read<WifiSetupCubit>();

    return Scaffold(
      backgroundColor: AppColors.white,
      body: DesignCanvas(
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            const Positioned(
              top: 60,
              left: -300,
              right: -300,
              child: BigTitle('WI-FI', fontSize: 360),
            ),
            Positioned(
              left: 60,
              right: 60,
              top: 400,
              bottom: 40,
              child: BlocBuilder<WifiSetupCubit, WifiSetupState>(
                builder: (context, state) => Column(
                  children: [
                    Text(
                      'Choose a network',
                      style: GoogleFonts.inter(
                        fontSize: 50,
                        fontWeight: FontWeight.w800,
                        color: AppColors.black,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      state.error.isEmpty
                          ? 'The robot will join this network.\nPull down to search again.'
                          : state.error,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.inter(
                        fontSize: 26,
                        fontWeight: FontWeight.w300,
                        height: 1.2,
                        color: state.error.isEmpty
                            ? AppColors.textDark
                            : AppColors.red,
                      ),
                    ),
                    const SizedBox(height: 28),
                    Expanded(
                      child: RefreshIndicator(
                        onRefresh: cubit.refreshNetworks,
                        child: ListView(
                          padding: EdgeInsets.zero,
                          physics: const AlwaysScrollableScrollPhysics(),
                          children: [
                            for (final WifiNetwork network in state.networks)
                              WifiNetworkTile(
                                network: network,
                                onTap: () => cubit.selectNetwork(network),
                              ),
                            WifiNetworkTile(onTap: cubit.selectOtherNetwork),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
