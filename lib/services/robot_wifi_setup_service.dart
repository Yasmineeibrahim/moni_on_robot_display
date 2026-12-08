import 'dart:async';
import 'dart:convert';

import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:moni_on_robot_display/models/robot_wifi_status.dart';
import 'package:moni_on_robot_display/models/wifi_network.dart';
import 'package:moni_on_robot_display/services/robot_ble_exception.dart';

/// Sets up the robot's Wi-Fi over Bluetooth Low Energy.
///
/// When the robot has had no Wi-Fi for about a minute it advertises as
/// `MONI-<robotId>`. There is no pairing: we connect straight from the app,
/// read the networks it can see, write the chosen network, then poll its
/// status until it reports the address it got.
///
/// Usage: [connect], then [readNetworks] (as often as needed), then [join].
/// Call [dispose] when leaving the screen.
class RobotWifiSetupService {
  static final Guid serviceUuid = Guid('6d6f6e69-0001-4000-8000-526f626f7400');
  static final Guid wifiUuid = Guid('6d6f6e69-0002-4000-8000-526f626f7400');
  static final Guid statusUuid = Guid('6d6f6e69-0003-4000-8000-526f626f7400');
  static final Guid networksUuid = Guid('6d6f6e69-0004-4000-8000-526f626f7400');

  static const String namePrefix = 'MONI-';
  static const Duration scanTimeout = Duration(seconds: 20);
  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration joinTimeout = Duration(seconds: 60);
  static const Duration pollEvery = Duration(seconds: 1);

  BluetoothDevice? _device;
  BluetoothCharacteristic? _wifi;
  BluetoothCharacteristic? _status;
  BluetoothCharacteristic? _networks;

  StreamSubscription<List<ScanResult>>? _scanSubscription;
  Completer<BluetoothDevice>? _scanResult;
  bool _disposed = false;

  /// Name the robot advertises for [robotId].
  static String bleName(String robotId) => '$namePrefix$robotId';

  /// True while the Bluetooth link to the robot is up.
  bool get isConnected => _device?.isConnected ?? false;

  /// Finds the robot, connects and looks up its characteristics.
  Future<void> connect(String robotId) async {
    await _checkBluetooth();
    final BluetoothDevice device = await _findRobot(robotId);
    _device = device;
    await _connectDevice(device);
  }

  /// Reads the Wi-Fi networks the robot can see, strongest first (the robot
  /// scans when this is read, which can take a few seconds).
  Future<List<WifiNetwork>> readNetworks() async {
    final List<int> bytes;
    try {
      await _ensureConnected();
      bytes = await _networks!.read(timeout: 20);
    } on RobotBleException {
      rethrow;
    } catch (_) {
      throw const RobotBleException(
        'Could not read the Wi-Fi list from the robot. Pull down to try again',
      );
    }

    try {
      final Object? json = jsonDecode(utf8.decode(bytes));
      if (json is! List) return const [];
      return [
        for (final Object? item in json)
          if (WifiNetwork.fromJson(item) case final WifiNetwork network)
            network,
      ];
    } on FormatException {
      return const [];
    }
  }

  /// Sends the Wi-Fi details, then reports the robot's status once a second
  /// until it connects, fails, says the ID is wrong, the Bluetooth link drops
  /// or [joinTimeout] passes (then the last status is just the last one seen).
  Stream<RobotWifiStatus> join({
    required String robotId,
    required String ssid,
    required String password,
  }) async* {
    try {
      await _ensureConnected();
      await _wifi!.write(
        utf8.encode(
          jsonEncode({'id': robotId, 'ssid': ssid, 'password': password}),
        ),
        allowLongWrite: true,
      );
    } on RobotBleException {
      rethrow;
    } catch (_) {
      throw const RobotBleException(
        'Could not send the Wi-Fi details. Check that the robot is still close',
      );
    }

    final DateTime deadline = DateTime.now().add(joinTimeout);
    while (!_disposed && DateTime.now().isBefore(deadline)) {
      RobotWifiStatus status;
      try {
        status = RobotWifiStatus.parse(utf8.decode(await _status!.read()));
      } catch (_) {
        yield RobotWifiStatus.linkLost;
        return;
      }
      yield status;
      if (status.isFinal) return;
      await Future.delayed(pollEvery);
    }
  }

  /// Cancels any scan and drops the Bluetooth link.
  Future<void> disconnect() async {
    await _stopScan();
    final BluetoothDevice? device = _device;
    if (device != null && device.isConnected) {
      try {
        await device.disconnect();
      } catch (_) {}
    }
  }

  /// Call when leaving the screen.
  Future<void> dispose() async {
    _disposed = true;
    final Completer<BluetoothDevice>? pending = _scanResult;
    if (pending != null && !pending.isCompleted) {
      pending.completeError(const RobotBleException('Cancelled'));
    }
    await disconnect();
  }

  Future<void> _checkBluetooth() async {
    final BluetoothAdapterState state = await FlutterBluePlus.adapterState
        .firstWhere((s) => s != BluetoothAdapterState.unknown)
        .timeout(
          const Duration(seconds: 5),
          onTimeout: () => BluetoothAdapterState.unavailable,
        );
    switch (state) {
      case BluetoothAdapterState.on:
        return;
      case BluetoothAdapterState.unauthorized:
        throw const RobotBleException(
          'Bluetooth is not allowed for this app. Allow it in Settings and try again',
        );
      case BluetoothAdapterState.unavailable:
        throw const RobotBleException('This device has no Bluetooth');
      default:
        throw const RobotBleException('Turn on Bluetooth and try again');
    }
  }

  Future<BluetoothDevice> _findRobot(String robotId) async {
    final String name = bleName(robotId);
    final Completer<BluetoothDevice> found = Completer();
    _scanResult = found;

    _scanSubscription = FlutterBluePlus.onScanResults.listen((results) {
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
      await FlutterBluePlus.startScan(
        withServices: [serviceUuid],
        timeout: scanTimeout,
      );
      return await found.future.timeout(
        scanTimeout + const Duration(seconds: 1),
        onTimeout: () => throw const RobotBleException(
          'Robot not found. It starts Bluetooth about 1 minute after it '
          'loses Wi-Fi. Keep the iPad close.',
        ),
      );
    } finally {
      await _stopScan();
    }
  }

  Future<void> _stopScan() async {
    await _scanSubscription?.cancel();
    _scanSubscription = null;
    if (FlutterBluePlus.isScanningNow) {
      try {
        await FlutterBluePlus.stopScan();
      } catch (_) {}
    }
  }

  Future<void> _connectDevice(BluetoothDevice device) async {
    try {
      await device.connect(
        // flutter_blue_plus is free for educational / non-profit use only.
        license: License.nonprofit,
        timeout: connectTimeout,
      );
    } catch (_) {
      throw const RobotBleException(
        'Could not connect to the robot. Keep the iPad close and try again',
      );
    }

    final List<BluetoothService> services;
    try {
      services = await device.discoverServices();
    } catch (_) {
      throw const RobotBleException(
          'Lost the Bluetooth connection to the robot');
    }

    BluetoothService? service;
    for (final BluetoothService s in services) {
      if (s.uuid == serviceUuid) service = s;
    }
    if (service == null) {
      await device.disconnect();
      throw const RobotBleException(
        'This device does not have the robot Wi-Fi setup service. '
        'Check that it is a Moni robot',
      );
    }

    BluetoothCharacteristic? find(Guid uuid) {
      for (final BluetoothCharacteristic c in service!.characteristics) {
        if (c.uuid == uuid) return c;
      }
      return null;
    }

    _wifi = find(wifiUuid);
    _status = find(statusUuid);
    _networks = find(networksUuid);
    if (_wifi == null || _status == null || _networks == null) {
      await device.disconnect();
      throw const RobotBleException(
        'The robot is missing part of its Wi-Fi setup service. '
        'Its software may be out of date',
      );
    }
  }

  /// Reconnects if the link dropped between steps (e.g. after a failed join).
  Future<void> _ensureConnected() async {
    final BluetoothDevice? device = _device;
    if (device == null) {
      throw const RobotBleException('Not connected to the robot');
    }
    if (device.isConnected) return;
    await _connectDevice(device);
  }
}
