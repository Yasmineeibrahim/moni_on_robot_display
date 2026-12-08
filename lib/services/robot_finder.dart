import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:moni_on_robot_display/models/robot_find_result.dart';
import 'package:moni_on_robot_display/scanning/services/robot_service.dart';
import 'package:moni_on_robot_display/services/robot_address_store.dart';
import 'package:network_info_plus/network_info_plus.dart';

/// Finds a robot that is already on the Wi-Fi, before any Bluetooth setup.
///
/// Candidates are tried in this order and the search stops at the first match:
///   1. the address saved last time
///   2. http://raspberrypi.local:8080
///   3. every address of this Wi-Fi's subnet (x.x.x.1-254) on port 8080
///
/// A candidate matches when `GET /id?id=<id>` answers 200 with
/// `{"name":"MONI","ok":true}`. A 403 or `ok:false` is a MONI robot with a
/// different ID: keep looking.
class RobotFinder {
  static const String mdnsHost = 'raspberrypi.local';
  static const int sweepParallel = 40;
  static const Duration sweepTimeout = Duration(milliseconds: 600);
  static const Duration knownTimeout = Duration(seconds: 2);

  final RobotAddressStore _store;
  final NetworkInfo _network;
  final http.Client _client;
  bool _cancelled = false;

  RobotFinder({
    RobotAddressStore? store,
    NetworkInfo? network,
    http.Client? client,
  })  : _store = store ?? RobotAddressStore(),
        _network = network ?? NetworkInfo(),
        _client = client ?? http.Client();

  Future<RobotFindResult> find(String robotId) async {
    bool sawWrongId = false;

    // 1 and 2: the addresses we already know
    final String? saved = await _store.load();
    final List<String> known = [
      if (saved != null && saved.isNotEmpty) saved,
      'http://$mdnsHost:${RobotService.port}',
    ];
    for (final String base in known) {
      if (_cancelled) return RobotFindResult.notFound;
      switch (await _check(base, robotId, knownTimeout)) {
        case _Match.match:
          return RobotFindResult(RobotFindKind.found, baseUrl: base);
        case _Match.wrongId:
          sawWrongId = true;
        case _Match.none:
          break;
      }
    }

    // 3: sweep this Wi-Fi's subnet
    final String? prefix = await _subnetPrefix();
    if (prefix != null) {
      String? foundBase;
      int next = 1;

      Future<void> worker() async {
        while (!_cancelled && foundBase == null) {
          final int host = next++;
          if (host > 254) return;
          final String base = 'http://$prefix.$host:${RobotService.port}';
          switch (await _check(base, robotId, sweepTimeout)) {
            case _Match.match:
              foundBase ??= base;
            case _Match.wrongId:
              sawWrongId = true;
            case _Match.none:
              break;
          }
        }
      }

      await Future.wait([for (int i = 0; i < sweepParallel; i++) worker()]);
      if (foundBase != null) {
        return RobotFindResult(RobotFindKind.found, baseUrl: foundBase!);
      }
    }

    return sawWrongId ? RobotFindResult.wrongId : RobotFindResult.notFound;
  }

  /// Stops a search in progress and frees the connection.
  void dispose() {
    _cancelled = true;
    _client.close();
  }

  /// "192.168.1" for an iPad on 192.168.1.x, or null without Wi-Fi.
  Future<String?> _subnetPrefix() async {
    try {
      final String? ip = await _network.getWifiIP();
      final List<String> parts = ip?.split('.') ?? const [];
      if (parts.length != 4) return null;
      return parts.take(3).join('.');
    } catch (_) {
      return null;
    }
  }

  Future<_Match> _check(String base, String robotId, Duration timeout) async {
    try {
      final Uri uri =
          Uri.parse('$base/id').replace(queryParameters: {'id': robotId});
      final http.Response response = await _client.get(uri).timeout(timeout);
      Map<String, dynamic>? json;
      try {
        final Object? decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic>) json = decoded;
      } on FormatException {
        // not a MONI robot
      }
      if (json == null || json['name'] != 'MONI') return _Match.none;
      if (response.statusCode == 200 && json['ok'] == true) {
        return _Match.match;
      }
      return _Match.wrongId; // 403 or ok:false
    } catch (_) {
      return _Match.none;
    }
  }
}

enum _Match { match, wrongId, none }
