import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:moni_on_robot_display/custom widgets/layout/loading_view.dart';
import 'package:moni_on_robot_display/custom widgets/wifi/wifi_networks_view.dart';
import 'package:moni_on_robot_display/custom widgets/wifi/wifi_password_view.dart';
import 'package:moni_on_robot_display/onboarding and connection/cubits/wifi_setup_cubit.dart';
import 'package:moni_on_robot_display/onboarding and connection/cubits/wifi_setup_state.dart';
import 'package:moni_on_robot_display/onboarding and connection/screens/connect_failed.dart';
import 'package:moni_on_robot_display/onboarding and connection/screens/successful_connect.dart';

class WifiScreen extends StatelessWidget {
  final String robotId;

  final String hint;

  const WifiScreen({super.key, required this.robotId, this.hint = ''});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => WifiSetupCubit(robotId: robotId, hint: hint)..start(),
      child: BlocConsumer<WifiSetupCubit, WifiSetupState>(
        listenWhen: (previous, current) => previous.step != current.step,
        listener: (context, state) {
          if (state.step == WifiSetupStep.connected) {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(
                builder: (context) => SuccessfulConnect(baseUrl: state.baseUrl),
              ),
            );
          } else if (state.step == WifiSetupStep.failed) {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(
                builder: (context) => ConnectFailed(message: state.failure),
              ),
            );
          }
        },
        buildWhen: (previous, current) =>
            previous.step != current.step ||
            previous.progress != current.progress ||
            previous.hint != current.hint,
        builder: (context, state) => switch (state.step) {
          WifiSetupStep.networks => const WifiNetworksView(),
          WifiSetupStep.password => const WifiPasswordView(),
          _ => LoadingView(message: state.progress, hint: state.hint),
        },
      ),
    );
  }
}
