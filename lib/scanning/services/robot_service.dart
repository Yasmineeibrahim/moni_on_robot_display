import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:moni_on_robot_display/models/map_picture.dart';
import 'package:moni_on_robot_display/scanning/models/map_readiness.dart';
import 'package:moni_on_robot_display/scanning/services/map_image_cleaner.dart';

/// Talks to the Raspberry Pi on the robot over the local network.
///
/// The Pi must be on the same Wi-Fi as the iPad and expose:
///   GET  /state              -> robot state (200 when the robot is ready)
///   GET  /nav?c={json}        -> a navigation command (explore, pause, ...)
///   GET  /stop?all=1         -> stop everything
///   GET  /map.png            -> the map picture
class RobotService {
  static const int port = 8080;

  /// Fallback address, used only when no address was found over Bluetooth.
  static const String defaultBaseUrl = 'http://192.168.137.115:$port';
  static const Duration _timeout = Duration(seconds: 2);

  final String baseUrl;
  final http.Client _client;

  RobotService({this.baseUrl = defaultBaseUrl, http.Client? client})
      : _client = client ?? http.Client();

  /// Returns true if the Pi answers and says it is ready. Tries a few times
  /// because the Pi's server can take a moment after it joins the Wi-Fi.
  Future<bool> connect({int attempts = 4}) async {
    for (int i = 0; i < attempts; i++) {
      if (await _call(() => _client.get(Uri.parse('$baseUrl/state')))) {
        return true;
      }
      if (i < attempts - 1) await Future.delayed(const Duration(seconds: 2));
    }
    return false;
  }

  /// Sends a navigation command, e.g. `{"cmd": "explore"}`. Returns true if
  /// the robot accepted it.
  Future<bool> sendNav(Map<String, dynamic> command) {
    final Uri uri = Uri.parse('$baseUrl/nav')
        .replace(queryParameters: {'c': jsonEncode(command)});
    return _call(() => _client.get(uri));
  }

  /// Stops the robot (everything). Returns true if it accepted.
  Future<bool> stop() =>
      _call(() => _client.get(Uri.parse('$baseUrl/stop?all=1')));

  /// The robot's state, or null when it does not answer.
  Future<Map<String, dynamic>?> fetchState() async {
    try {
      final http.Response response =
          await _client.get(Uri.parse('$baseUrl/state')).timeout(_timeout);
      if (response.statusCode != 200) return null;
      final Object? json = jsonDecode(response.body);
      return json is Map<String, dynamic> ? json : null;
    } catch (_) {
      return null;
    }
  }

  /// The area in square metres the robot has on record for the 3D scan
  /// called [session] (from `/scans.json`), or null when it has none.
  Future<double?> fetchScanArea(String session) async {
    try {
      final http.Response response =
          await _client.get(Uri.parse('$baseUrl/scans.json')).timeout(_timeout);
      if (response.statusCode != 200) return null;
      final Object? list = jsonDecode(response.body);
      if (list is! List) return null;
      for (final Object? scan in list) {
        if (scan is Map && scan['name'] == session) {
          final Object? area = scan['area_m2'];
          return area is num ? area.toDouble() : null;
        }
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  /// Makes sure the robot has a map to scan on. When it says this place
  /// matches none of its saved maps (the first scan here), a new map is
  /// started; then waits until the robot is done with "Where am I?".
  ///
  /// The robot can stop answering for a while as it restarts its software for
  /// the new map, so silence after that request is not a lost connection.
  Future<MapReadiness> ensureMap({
    Duration timeout = const Duration(seconds: 90),
  }) async {
    final DateTime deadline = DateTime.now().add(timeout);
    bool askedForNewMap = false;
    bool accepted = false;
    int misses = 0;
    while (DateTime.now().isBefore(deadline)) {
      final Map<String, dynamic>? json = await fetchState();
      if (json == null) {
        if (!askedForNewMap && ++misses >= 5) break;
      } else {
        misses = 0;
        final Object? nav = json['nav'];
        final Object? whereAmI = nav is Map ? nav['whereami'] : null;
        final Object? state = whereAmI is Map ? whereAmI['state'] : null;
        if (state == null || state == 'idle') return MapReadiness.ready;
        if (state == 'ask' || state == 'newspace') {
          return MapReadiness.needsAnswer;
        }
        if (state == 'nomatch' && !accepted) {
          // the reply may be lost while the robot restarts, so count the
          // request as made even when it is not confirmed
          askedForNewMap = true;
          accepted = await sendNav({
            'cmd': 'whereami_answer',
            'a': 'new',
            'name': _newMapName(),
          });
        }
        // otherwise it is still checking or switching: wait
      }
      await Future.delayed(const Duration(seconds: 1));
    }
    return MapReadiness.unreachable;
  }

  /// A name made from the date and time, e.g. "Scan 2026-12-16 17.43".
  static String _newMapName() {
    final DateTime now = DateTime.now();
    String two(int n) => n.toString().padLeft(2, '0');
    return 'Scan ${now.year}-${two(now.month)}-${two(now.day)} '
        '${two(now.hour)}.${two(now.minute)}';
  }

  /// The map picture, or null when there is none.
  Future<MapPicture?> fetchMap() async {
    try {
      final http.Response response =
          await _client.get(Uri.parse('$baseUrl/map.png')).timeout(_timeout);
      if (response.statusCode != 200) return null;
      return readMapPicture(response.bodyBytes);
    } catch (_) {
      return null;
    }
  }

  Future<bool> _call(Future<http.Response> Function() request) async {
    try {
      final http.Response response = await request().timeout(_timeout);
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  void dispose() => _client.close();
}
