import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:moni_on_robot_display/custom widgets/wifi/connect_view.dart';
import 'package:moni_on_robot_display/custom widgets/layout/loading_view.dart';
import 'package:moni_on_robot_display/onboarding and connection/cubits/connect_bloc.dart';
import 'package:moni_on_robot_display/onboarding and connection/cubits/connect_state.dart';
import 'package:moni_on_robot_display/onboarding and connection/screens/connect_failed.dart';
import 'package:moni_on_robot_display/onboarding and connection/screens/successful_connect.dart';
import 'package:moni_on_robot_display/onboarding and connection/screens/wifi_screen.dart';

/// Asks for the robot ID, then looks for the robot on the Wi-Fi. Only when
/// no robot answers there does it continue with the Bluetooth Wi-Fi setup.
class ConnectScreen extends StatelessWidget {
  static const String notOnWifiHint =
      'Robot not found on this Wi-Fi. If it has no Wi-Fi, wait 1 minute for it '
      'to start Bluetooth setup.';

  /// Robot ID to show already filled in (the last one used).
  final String initialId;

  const ConnectScreen({super.key, this.initialId = ''});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ConnectBloc(initialId: initialId),
      child: BlocConsumer<ConnectBloc, ConnectState>(
        listenWhen: (previous, current) => previous.status != current.status,
        listener: (context, state) {
          final NavigatorState navigator = Navigator.of(context);
          switch (state.status) {
            case ConnectStatus.found:
              navigator.push(MaterialPageRoute(
                builder: (_) => SuccessfulConnect(baseUrl: state.baseUrl),
              ));
            case ConnectStatus.wrongId:
              navigator.push(MaterialPageRoute(
                builder: (_) => const ConnectFailed(message: 'Wrong robot ID'),
              ));
            case ConnectStatus.notFound:
              navigator.push(MaterialPageRoute(
                builder: (_) => WifiScreen(
                  robotId: state.robotId,
                  hint: notOnWifiHint,
                ),
              ));
            case ConnectStatus.bluetooth:
              navigator.push(MaterialPageRoute(
                builder: (_) => WifiScreen(robotId: state.robotId),
              ));
            case ConnectStatus.editing:
            case ConnectStatus.searching:
              break;
          }
        },
        buildWhen: (previous, current) =>
            (previous.status == ConnectStatus.searching) !=
            (current.status == ConnectStatus.searching),
        builder: (context, state) => state.status == ConnectStatus.searching
            ? const LoadingView(message: 'Looking for your robot on Wi-Fi...')
            : const ConnectView(),
      ),
    );
  }
}
