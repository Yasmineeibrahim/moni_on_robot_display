import 'dart:async';
import 'dart:convert';

import 'package:flutter_blue_plus/flutter_blue_plus.dart';

class RobotBleException implements Exception {
  final String message;

  const RobotBleException(this.message);

  @override
  String toString() => message;
}

/// Sets up the robot's Wi-Fi over Bluetooth Low Energy.
///
/// The Pi advertises a BLE service named after the robot ID. We connect,
/// write the Wi-Fi name and password, then read the Pi's status until it
/// reports the IP address it got on that Wi-Fi.
///
/// Status values the Pi reports: `idle`, `connecting`, `connected:<ip>`,
/// `failed`.
class RobotBleService {
  static final Guid serviceUuid = Guid('6d6f6e69-0001-4000-8000-526f626f7400');
  static final Guid wifiUuid = Guid('6d6f6e69-0002-4000-8000-526f626f7400');
  static final Guid statusUuid = Guid('6d6f6e69-0003-4000-8000-526f626f7400');

  static const Duration _scanTimeout = Duration(seconds: 10);
  static const Duration _wifiTimeout = Duration(seconds: 40);

  /// Name the Pi advertises. Kept short so it fits in the BLE advert.
  static String bleName(String robotId) => 'M-$robotId';

  /// Returns the robot's IP address once it has joined the Wi-Fi.
  Future<String> provisionWifi({
    required String robotId,
    required String ssid,
    required String password,
  }) async {
    await _checkBluetoothIsOn();
    final BluetoothDevice device = await _findRobot(robotId);

    try {
      await device.connect(
        // flutter_blue_plus is free for educational / non-profit use only.
        license: License.nonprofit,
        timeout: const Duration(seconds: 15),
      );
      final List<BluetoothService> services = await device.discoverServices();
      final BluetoothService service =
          services.firstWhere((s) => s.uuid == serviceUuid);
      final BluetoothCharacteristic wifi =
          service.characteristics.firstWhere((c) => c.uuid == wifiUuid);
      final BluetoothCharacteristic status =
          service.characteristics.firstWhere((c) => c.uuid == statusUuid);

      await wifi.write(
        utf8.encode(jsonEncode({'ssid': ssid, 'password': password})),
      );
      return await _waitForIp(status, ssid);
    } on RobotBleException {
      rethrow;
    } catch (_) {
      throw const RobotBleException(
          'Lost the Bluetooth connection to the robot');
    } finally {
      await device.disconnect();
    }
  }

  Future<void> _checkBluetoothIsOn() async {
    final BluetoothAdapterState state = await FlutterBluePlus.adapterState
        .firstWhere((s) => s != BluetoothAdapterState.unknown);
    if (state != BluetoothAdapterState.on) {
      throw const RobotBleException('Turn on Bluetooth and try again');
    }
  }

  Future<BluetoothDevice> _findRobot(String robotId) async {
    final String name = bleName(robotId);
    final Completer<BluetoothDevice> found = Completer();

    final StreamSubscription<List<ScanResult>> subscription =
        FlutterBluePlus.onScanResults.listen((results) {
      for (final ScanResult r in results) {
        final String advertised = r.advertisementData.advName.isNotEmpty
            ? r.advertisementData.advName
            : r.device.platformName;
        if (advertised == name && !found.isCompleted) {
          found.complete(r.device);
        }
      }
    });

    try {
      await FlutterBluePlus.startScan(withServices: [serviceUuid]);
      return await found.future.timeout(
        _scanTimeout,
        onTimeout: () =>
            throw RobotBleException('Robot $robotId not found nearby'),
      );
    } finally {
      await FlutterBluePlus.stopScan();
      await subscription.cancel();
    }
  }

  Future<String> _waitForIp(
    BluetoothCharacteristic status,
    String ssid,
  ) async {
    final DateTime deadline = DateTime.now().add(_wifiTimeout);

    while (DateTime.now().isBefore(deadline)) {
      final String value = utf8.decode(await status.read());
      if (value.startsWith('connected:')) {
        return value.substring('connected:'.length);
      }
      if (value == 'failed') {
        throw RobotBleException(
          'The robot could not join "$ssid". Check the name and password',
        );
      }
      await Future.delayed(const Duration(seconds: 1));
    }
    throw const RobotBleException('The robot took too long to join the Wi-Fi');
  }
}
