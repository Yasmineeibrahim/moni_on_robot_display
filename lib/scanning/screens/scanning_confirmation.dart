import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:moni_on_robot_display/scanning/cubits/scan_bloc.dart';
import 'package:moni_on_robot_display/scanning/models/scan_mode.dart';
import 'package:moni_on_robot_display/scanning/services/robot_service.dart';
import 'package:moni_on_robot_display/custom widgets/scan/scan_view.dart';

class ScanningConfirmation extends StatelessWidget {
  /// Address of the robot on the Wi-Fi, e.g. http://192.168.1.42:8080
  final String baseUrl;

  /// What to scan.
  final ScanMode mode;

  /// Corners of the area in map metres (for a specific-area scan).
  final List<Offset> polygon;

  const ScanningConfirmation({
    super.key,
    required this.baseUrl,
    required this.mode,
    this.polygon = const [],
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ScanBloc(
        RobotService(baseUrl: baseUrl),
        mode: mode,
        polygon: polygon,
      ),
      child: ScanView(mode: mode),
    );
  }
}
