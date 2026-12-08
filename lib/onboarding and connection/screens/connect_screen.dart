import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:moni_on_robot_display/onboarding and connection/cubits/connect_bloc.dart';
import 'package:moni_on_robot_display/onboarding and connection/cubits/connect_state.dart';
import 'package:moni_on_robot_display/onboarding and connection/screens/wifi_screen.dart';
import 'package:moni_on_robot_display/custom%20widgets/connect_view.dart';

class ConnectScreen extends StatelessWidget {
  /// Robot ID to show already filled in (the last one used).
  final String initialId;

  const ConnectScreen({super.key, this.initialId = ''});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ConnectBloc(initialId: initialId),
      child: BlocListener<ConnectBloc, ConnectState>(
        listenWhen: (_, current) => current.status == ConnectStatus.connected,
        listener: (context, state) {
          FocusScope.of(context).unfocus();
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => WifiScreen(robotId: state.robotId),
            ),
          );
        },
        child: const ConnectView(),
      ),
    );
  }
}
