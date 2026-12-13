import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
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

  /// The map picture, or null when there is none.
  Future<Uint8List?> fetchMap() async {
    try {
      final http.Response response =
          await _client.get(Uri.parse('$baseUrl/map.png')).timeout(_timeout);
      if (response.statusCode != 200) return null;
      return makeUnknownTransparent(response.bodyBytes);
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
