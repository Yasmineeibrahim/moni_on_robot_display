import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:moni_on_robot_display/models/robot_wifi_status.dart';
import 'package:moni_on_robot_display/models/wifi_network.dart';
import 'package:moni_on_robot_display/onboarding and connection/cubits/wifi_setup_state.dart';
import 'package:moni_on_robot_display/scanning/services/robot_service.dart';
import 'package:moni_on_robot_display/services/robot_address_store.dart';
import 'package:moni_on_robot_display/services/robot_ble_exception.dart';
import 'package:moni_on_robot_display/services/robot_wifi_setup_service.dart';

/// Walks through the robot's Wi-Fi setup over Bluetooth: find the robot,
/// pick a network, type the password, wait until the robot has joined.
class WifiSetupCubit extends Cubit<WifiSetupState> {
  static const Duration _reappearTimeout = Duration(seconds: 30);
  static const Duration _reappearEvery = Duration(seconds: 3);

  final String robotId;
  final String hint;
  final RobotWifiSetupService _ble;
  final RobotAddressStore _store;

  WifiSetupCubit({
    required this.robotId,
    this.hint = '',
    RobotWifiSetupService? ble,
    RobotAddressStore? store,
  })  : _ble = ble ?? RobotWifiSetupService(),
        _store = store ?? RobotAddressStore(),
        super(WifiSetupState(hint: hint));

  /// Finds the robot, connects and reads the network list.
  Future<void> start() async {
    emit(WifiSetupState(hint: hint));
    try {
      await _ble.connect(robotId);
      await _store.saveRobotId(robotId); // verified: remember it for next time
      final List<WifiNetwork> networks = await _ble.readNetworks();
      if (isClosed) return;
      emit(state.copyWith(step: WifiSetupStep.networks, networks: networks));
    } on RobotBleException catch (e) {
      _fail(e.message);
    }
  }

  /// Pull to refresh: reads the network list again.
  Future<void> refreshNetworks() async {
    try {
      final List<WifiNetwork> networks = await _ble.readNetworks();
      if (isClosed) return;
      emit(state.copyWith(networks: networks));
    } on RobotBleException catch (e) {
      if (!isClosed) emit(state.copyWith(error: e.message));
    }
  }

  void selectNetwork(WifiNetwork network) => emit(state.copyWith(
        step: WifiSetupStep.password,
        ssid: network.ssid,
        needsPassword: network.lock,
        customNetwork: false,
        password: '',
        showPassword: false,
        error: '',
      ));

  void selectOtherNetwork() => emit(state.copyWith(
        step: WifiSetupStep.password,
        ssid: '',
        needsPassword: true,
        customNetwork: true,
        password: '',
        showPassword: false,
        error: '',
      ));

  void backToNetworks() =>
      emit(state.copyWith(step: WifiSetupStep.networks, error: ''));

  void ssidChanged(String ssid) => emit(state.copyWith(ssid: ssid));

  void passwordChanged(String password) =>
      emit(state.copyWith(password: password));

  void toggleShowPassword() =>
      emit(state.copyWith(showPassword: !state.showPassword));

  /// Sends the network to the robot and waits for the result.
  Future<void> join() async {
    if (!state.canJoin || state.step != WifiSetupStep.password) return;
    final String ssid = state.ssid.trim();
    final String password = state.needsPassword ? state.password : '';

    emit(state.copyWith(
      step: WifiSetupStep.joining,
      progress: 'Robot is joining $ssid...',
      error: '',
    ));

    try {
      RobotWifiStatus? last;
      await for (final RobotWifiStatus status in _ble.join(
        robotId: robotId,
        ssid: ssid,
        password: password,
      )) {
        if (isClosed) return;
        switch (status.kind) {
          case RobotWifiStatusKind.idle:
          case RobotWifiStatusKind.connecting:
          case RobotWifiStatusKind.verified:
            last = status;
          case RobotWifiStatusKind.connected:
            await _succeed('http://${status.ip}:${RobotService.port}');
            return;
          case RobotWifiStatusKind.failed:
            _retryable(
              'Could not join $ssid: wrong password or out of range. '
              'The robot went back to its previous Wi-Fi.',
            );
            return;
          case RobotWifiStatusKind.wrongId:
            _fail(RobotWifiSetupService.wrongIdMessage);
            return;
          case RobotWifiStatusKind.locked:
            _fail(RobotWifiSetupService.lockedMessage);
            return;
          case RobotWifiStatusKind.linkLost:
            await _waitForRobot(ssid);
            return;
        }
      }
      if (isClosed) return;
      // 60 s passed without a final answer
      if (last != null) {
        _retryable('The robot took too long to join $ssid. Try again.');
      }
    } on RobotBleException catch (e) {
      _retryable(e.message);
    }
  }

  /// The Bluetooth link dropped while the robot was joining. The robot turns
  /// Bluetooth off once it is on a Wi-Fi, so wait and look for it on the
  /// network (at the address saved from last time) instead of calling it a crash.
  Future<void> _waitForRobot(String ssid) async {
    emit(state.copyWith(
        progress: 'Waiting for the robot to appear on $ssid...'));
    final String? saved = await _store.load();
    final DateTime deadline = DateTime.now().add(_reappearTimeout);

    while (!isClosed && DateTime.now().isBefore(deadline)) {
      if (saved != null) {
        final RobotService robot = RobotService(baseUrl: saved);
        final bool reachable = await robot.connect(attempts: 1);
        robot.dispose();
        if (reachable) {
          await _succeed(saved);
          return;
        }
      }
      await Future.delayed(_reappearEvery);
    }
    if (isClosed) return;
    _fail(
      'Bluetooth to the robot was lost while it was joining $ssid. '
      'Check that the robot is on the network, then try again.',
    );
  }

  /// The robot says it is on the Wi-Fi: make sure the app can really reach
  /// it before showing success, so a failure shows here and not on the scan
  /// screen.
  Future<void> _succeed(String baseUrl) async {
    await _ble.disconnect();
    if (isClosed) return;
    emit(state.copyWith(progress: 'Connecting to the robot...'));

    final RobotService robot = RobotService(baseUrl: baseUrl);
    final bool reachable = await robot.connect();
    robot.dispose();
    if (isClosed) return;
    if (!reachable) {
      _fail(
        'The robot joined the Wi-Fi but the app could not reach it. '
        'Make sure the iPad is on the same Wi-Fi as the robot.',
      );
      return;
    }

    await _store.save(baseUrl);
    if (isClosed) return;
    emit(state.copyWith(step: WifiSetupStep.connected, baseUrl: baseUrl));
  }

  /// Go back to the password step with a message, so the user can retry.
  void _retryable(String message) {
    if (isClosed) return;
    emit(state.copyWith(step: WifiSetupStep.password, error: message));
  }

  void _fail(String message) {
    if (isClosed) return;
    emit(state.copyWith(step: WifiSetupStep.failed, failure: message));
  }

  @override
  Future<void> close() {
    _ble.dispose();
    return super.close();
  }
}
