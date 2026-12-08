import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:moni_on_robot_display/onboarding and connection/cubits/wifi_bloc.dart';
import 'package:moni_on_robot_display/onboarding and connection/cubits/wifi_state.dart';
import 'package:moni_on_robot_display/onboarding and connection/screens/loading_screen.dart';
import 'package:moni_on_robot_display/onboarding and connection/widgets/wifi_view.dart';

/// Asks for the Wi-Fi the robot should join. The details are sent to the
/// robot over Bluetooth on the next screen.
class WifiScreen extends StatelessWidget {
  final String robotId;

  const WifiScreen({super.key, required this.robotId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => WifiBloc(),
      child: BlocListener<WifiBloc, WifiState>(
        listenWhen: (_, current) => current.status == WifiStatus.submitted,
        listener: (context, state) {
          FocusScope.of(context).unfocus();
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => LoadingScreen(
                robotId: robotId,
                ssid: state.ssid.trim(),
                password: state.password,
              ),
            ),
          );
        },
        child: const WifiView(),
      ),
    );
  }
}
