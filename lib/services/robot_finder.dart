import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:moni_on_robot_display/models/robot_find_result.dart';
import 'package:moni_on_robot_display/scanning/services/robot_service.dart';
import 'package:moni_on_robot_display/services/robot_address_store.dart';
import 'package:network_info_plus/network_info_plus.dart';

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

  void dispose() {
    _cancelled = true;
    _client.close();
  }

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
        json = null;
      }
      if (json == null || json['name'] != 'MONI') return _Match.none;
      if (response.statusCode == 200 && json['ok'] == true) {
        return _Match.match;
      }
      return _Match.wrongId;
    } catch (_) {
      return _Match.none;
    }
  }
}

enum _Match { match, wrongId, none }
