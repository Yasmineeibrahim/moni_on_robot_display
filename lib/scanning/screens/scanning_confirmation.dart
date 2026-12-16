import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:moni_on_robot_display/scanning/cubits/scan_bloc.dart';
import 'package:moni_on_robot_display/scanning/models/scan_mode.dart';
import 'package:moni_on_robot_display/scanning/services/robot_service.dart';
import 'package:moni_on_robot_display/custom widgets/scan/scan_view.dart';

class ScanningConfirmation extends StatelessWidget {
  final String baseUrl;

  final ScanMode mode;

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
