import 'dart:typed_data';

enum CameraStatus { connecting, live, offline }

class CameraState {
  final CameraStatus status;
  final Uint8List? frame;
  final int lidar;
  final int camera;
  final int imu;

  const CameraState({
    this.status = CameraStatus.connecting,
    this.frame,
    this.lidar = 0,
    this.camera = 0,
    this.imu = 0,
  });

  CameraState withFrame(Uint8List frame) => CameraState(
        status: CameraStatus.live,
        frame: frame,
        lidar: lidar,
        camera: camera,
        imu: imu,
      );

  CameraState offline() => CameraState(
        status: CameraStatus.offline,
        lidar: lidar,
        camera: camera,
        imu: imu,
      );

  CameraState withHealth({
    required int lidar,
    required int camera,
    required int imu,
  }) =>
      CameraState(
        status: status,
        frame: frame,
        lidar: lidar,
        camera: camera,
        imu: imu,
      );
}
