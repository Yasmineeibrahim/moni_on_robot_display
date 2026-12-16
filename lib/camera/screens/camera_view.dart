import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:moni_on_robot_display/camera/cubits/camera_cubit.dart';
import 'package:moni_on_robot_display/camera/cubits/camera_state.dart';
import 'package:moni_on_robot_display/custom widgets/bars/danger_bar.dart';
import 'package:moni_on_robot_display/custom widgets/camera/camera_feed.dart';
import 'package:moni_on_robot_display/custom widgets/camera/camera_offline.dart';

class CameraView extends StatelessWidget {
  const CameraView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => CameraCubit()..start(),
      child: BlocBuilder<CameraCubit, CameraState>(
        builder: (context, state) {
          final frame = state.frame;

          return Column(
            children: [
              SizedBox(
                height: 610,
                width: double.infinity,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(48),
                  child: frame != null
                      ? CameraFeed(frame: frame)
                      : CameraOffline(
                          message: state.status == CameraStatus.connecting
                              ? 'Connecting to the camera...'
                              : 'Camera is not on',
                        ),
                ),
              ),
              const SizedBox(height: 16),
              DangerBar(
                icon: Icons.sensors,
                label: 'LiDAR',
                percent: state.lidar,
              ),
              DangerBar(
                icon: Icons.photo_camera_outlined,
                label: 'Camera',
                percent: state.camera,
              ),
              DangerBar(
                icon: Icons.control_camera,
                label: 'IMU',
                percent: state.imu,
              ),
              const DangerBar(
                icon: Icons.location_on_outlined,
                label: 'GPS',
                percent: null,
              ),
            ],
          );
        },
      ),
    );
  }
}
