import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:moni_on_robot_display/scanning/cubits/scan_bloc.dart';
import 'package:moni_on_robot_display/scanning/cubits/scan_event.dart';
import 'package:moni_on_robot_display/scanning/services/robot_service.dart';
import 'package:moni_on_robot_display/scanning/widgets/scan_view.dart';

class ScanningConfirmation extends StatelessWidget {
  /// Address of the robot on the Wi-Fi, e.g. http://192.168.1.42:8000
  final String baseUrl;

  const ScanningConfirmation({super.key, required this.baseUrl});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ScanBloc(RobotService(baseUrl: baseUrl))
        ..add(const ScanConnectRequested()),
      child: const ScanView(),
    );
  }
}
