import 'dart:async';
import 'dart:convert';

import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:moni_on_robot_display/models/robot_wifi_status.dart';
import 'package:moni_on_robot_display/models/wifi_network.dart';
import 'package:moni_on_robot_display/services/robot_ble_exception.dart';

/// Sets up the robot's Wi-Fi over Bluetooth Low Energy.
///
/// When the robot has had no Wi-Fi for about a minute it advertises as
/// `MONI` (the robot ID is not in the name). There is no pairing: we connect
/// straight from the app, prove the robot ID, read the networks it can see,
/// write the chosen network, then poll its status until it reports the
/// address it got.
///
/// Usage: [connect] (finds a robot and verifies the ID), then
/// [readNetworks] (as often as needed), then [join]. Call [dispose] when
/// leaving the screen.
class RobotWifiSetupService {
  static final Guid serviceUuid = Guid('6d6f6e69-0001-4000-8000-526f626f7400');
  static final Guid wifiUuid = Guid('6d6f6e69-0002-4000-8000-526f626f7400');
  static final Guid statusUuid = Guid('6d6f6e69-0003-4000-8000-526f626f7400');
  static final Guid networksUuid = Guid('6d6f6e69-0004-4000-8000-526f626f7400');
  static final Guid idUuid = Guid('6d6f6e69-0005-4000-8000-526f626f7400');

  static const String bleName = 'MONI';
  static const Duration scanTimeout = Duration(seconds: 20);

  /// After the first robot is seen, keep scanning a little for other robots.
  static const Duration gatherOthers = Duration(seconds: 2);
  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration verifyTimeout = Duration(seconds: 3);
  static const Duration joinTimeout = Duration(seconds: 60);
  static const Duration pollEvery = Duration(seconds: 1);

  static const String noPairing =
      "Don't pair from iPad Settings - use this app.";
  static const String notFoundMessage =
      'Robot not found. It starts Bluetooth about 1 minute after it loses '
      'Wi-Fi. Keep the iPad close. $noPairing';
  static const String bluetoothOffMessage =
      'Turn on Bluetooth and try again. $noPairing';
  static const String wrongIdMessage = 'Wrong robot ID';
  static const String lockedMessage =
      'Too many wrong tries. Wait 1 minute and try again.';

  BluetoothDevice? _device;
  BluetoothCharacteristic? _wifi;
  BluetoothCharacteristic? _status;
  BluetoothCharacteristic? _networks;
  BluetoothCharacteristic? _id;

  StreamSubscription<List<ScanResult>>? _scanSubscription;
  Completer<void>? _firstRobot;
  bool _disposed = false;

  /// True while the Bluetooth link to the robot is up.
  bool get isConnected => _device?.isConnected ?? false;

  /// Finds a robot and proves the robot ID to it. If several robots are
  /// nearby, tries them strongest signal first until one accepts the ID.
  Future<void> connect(String robotId) async {
    await _checkBluetooth();
    final List<BluetoothDevice> robots = await _findRobots();

    bool sawWrongId = false;
    bool sawLocked = false;
    RobotBleException? lastError;

    for (final BluetoothDevice device in robots) {
      if (_disposed) throw const RobotBleException('Cancelled');
      _device = device;
      try {
        await _connectDevice(device);
        final RobotWifiStatusKind result = await _verify(robotId);
        if (result == RobotWifiStatusKind.verified) return;
        if (result == RobotWifiStatusKind.locked) {
          sawLocked = true;
        } else {
          sawWrongId = true;
        }
        await _safeDisconnect(device);
      } on RobotBleException catch (e) {
        lastError = e;
        await _safeDisconnect(device);
      }
    }

    if (sawWrongId) throw const RobotBleException(wrongIdMessage);
    if (sawLocked) throw const RobotBleException(lockedMessage);
    throw lastError ?? const RobotBleException(notFoundMessage);
  }

  /// Reads the Wi-Fi networks the robot can see, strongest first (the robot
  /// scans when this is read, which can take a few seconds). Only works after
  /// [connect] verified the ID; before that the robot answers with [].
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
  /// until it connects, fails, refuses the ID, the Bluetooth link drops or
  /// [joinTimeout] passes. The ID is verified for 10 minutes only, so if the
  /// robot answers `wrong_id` we verify again once and resend.
  Stream<RobotWifiStatus> join({
    required String robotId,
    required String ssid,
    required String password,
  }) async* {
    Future<void> send() => _writeJoin(robotId, ssid, password);

    await send();
    bool reverified = false;
    final DateTime deadline = DateTime.now().add(joinTimeout);

    // The robot sets "connecting" a moment after the write; an older answer
    // (e.g. a previous "failed") must not be taken for this attempt.
    await Future.delayed(pollEvery);

    while (!_disposed && DateTime.now().isBefore(deadline)) {
      RobotWifiStatus status;
      try {
        status = RobotWifiStatus.parse(utf8.decode(await _status!.read()));
      } catch (_) {
        yield RobotWifiStatus.linkLost;
        return;
      }

      if (status.kind == RobotWifiStatusKind.wrongId && !reverified) {
        reverified = true;
        final RobotWifiStatusKind result = await _verify(robotId);
        if (result != RobotWifiStatusKind.verified) {
          yield RobotWifiStatus(result);
          return;
        }
        await send();
        await Future.delayed(pollEvery);
        continue;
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
    if (device != null) await _safeDisconnect(device);
  }

  /// Call when leaving the screen.
  Future<void> dispose() async {
    _disposed = true;
    final Completer<void>? scanning = _firstRobot;
    if (scanning != null && !scanning.isCompleted) {
      scanning.completeError(const RobotBleException('Cancelled'));
    }
    await disconnect();
  }

  Future<void> _writeJoin(String robotId, String ssid, String password) async {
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
  }

  /// Sends the typed robot ID and reads the robot's answer: verified,
  /// wrongId or locked. Waits up to [verifyTimeout] if it still says idle.
  Future<RobotWifiStatusKind> _verify(String robotId) async {
    try {
      await _id!.write(utf8.encode(jsonEncode({'id': robotId})));
      final DateTime deadline = DateTime.now().add(verifyTimeout);
      while (true) {
        final RobotWifiStatus status =
            RobotWifiStatus.parse(utf8.decode(await _status!.read()));
        switch (status.kind) {
          case RobotWifiStatusKind.verified:
          case RobotWifiStatusKind.wrongId:
          case RobotWifiStatusKind.locked:
            return status.kind;
          default:
            break;
        }
        if (!DateTime.now().isBefore(deadline)) {
          throw const RobotBleException(
            'The robot did not answer. Keep the iPad close and try again',
          );
        }
        await Future.delayed(const Duration(milliseconds: 500));
      }
    } on RobotBleException {
      rethrow;
    } catch (_) {
      throw const RobotBleException(
          'Lost the Bluetooth connection to the robot');
    }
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
        throw const RobotBleException(bluetoothOffMessage);
    }
  }

  /// Scans for robots (they advertise the setup service and the name MONI)
  /// and returns every one seen, strongest signal first.
  Future<List<BluetoothDevice>> _findRobots() async {
    final Map<DeviceIdentifier, ScanResult> found = {};
    final Completer<void> first = Completer();
    _firstRobot = first;

    _scanSubscription = FlutterBluePlus.onScanResults.listen((results) {
      for (final ScanResult r in results) {
        final String advertised = r.advertisementData.advName.isNotEmpty
            ? r.advertisementData.advName
            : r.device.platformName;
        final bool isRobot =
            r.advertisementData.serviceUuids.contains(serviceUuid) ||
                advertised == bleName;
        if (!isRobot) continue;
        found[r.device.remoteId] = r;
        if (!first.isCompleted) first.complete();
      }
    });

    try {
      await FlutterBluePlus.startScan(
        withServices: [serviceUuid],
        withNames: [bleName],
        timeout: scanTimeout,
      );
      await first.future.timeout(
        scanTimeout + const Duration(seconds: 1),
        onTimeout: () => throw const RobotBleException(notFoundMessage),
      );
      await Future.delayed(gatherOthers);
    } finally {
      _firstRobot = null;
      await _stopScan();
    }

    final List<ScanResult> sorted = found.values.toList()
      ..sort((a, b) => b.rssi.compareTo(a.rssi));
    return [for (final ScanResult r in sorted) r.device];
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

  Future<void> _safeDisconnect(BluetoothDevice device) async {
    if (!device.isConnected) return;
    try {
      await device.disconnect();
    } catch (_) {}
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
    _id = find(idUuid);
    if (_wifi == null || _status == null || _networks == null || _id == null) {
      throw const RobotBleException(
        'The robot is missing part of its Wi-Fi setup service. '
        'Its software may be out of date',
      );
    }
  }

  /// Reconnects if the link dropped between steps (e.g. after a failed join).
  /// The robot remembers a verified ID for 10 minutes, so no new check is
  /// needed; [join] verifies again if the robot says wrong_id.
  Future<void> _ensureConnected() async {
    final BluetoothDevice? device = _device;
    if (device == null) {
      throw const RobotBleException('Not connected to the robot');
    }
    if (device.isConnected) return;
    await _connectDevice(device);
  }
}
