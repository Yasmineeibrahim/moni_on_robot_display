import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:moni_on_robot_display/onboarding and connection/cubits/loading_bloc.dart';
import 'package:moni_on_robot_display/onboarding and connection/cubits/loading_event.dart';
import 'package:moni_on_robot_display/onboarding and connection/cubits/loading_state.dart';
import 'package:moni_on_robot_display/onboarding and connection/screens/connect_failed.dart';
import 'package:moni_on_robot_display/onboarding and connection/screens/successful_connect.dart';
import 'package:moni_on_robot_display/onboarding and connection/widgets/loading_view.dart';
import 'package:moni_on_robot_display/services/robot_ble_service.dart';

class LoadingScreen extends StatelessWidget {
  final String robotId;
  final String ssid;
  final String password;

  const LoadingScreen({
    super.key,
    required this.robotId,
    required this.ssid,
    required this.password,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => LoadingBloc(RobotBleService())
        ..add(LoadingStarted(
          robotId: robotId,
          ssid: ssid,
          password: password,
        )),
      child: MultiBlocListener(
        listeners: [
          BlocListener<LoadingBloc, LoadingState>(
            listenWhen: (_, current) => current.status == LoadingStatus.done,
            listener: (context, state) {
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(
                  builder: (context) =>
                      SuccessfulConnect(baseUrl: state.baseUrl),
                ),
              );
            },
          ),
          BlocListener<LoadingBloc, LoadingState>(
            listenWhen: (_, current) => current.status == LoadingStatus.failed,
            listener: (context, state) {
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (context) => const ConnectFailed()),
              );
            },
          ),
        ],
        child: const LoadingView(),
      ),
    );
  }
}
