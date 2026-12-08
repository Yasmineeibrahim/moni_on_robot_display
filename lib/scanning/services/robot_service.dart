import 'package:http/http.dart' as http;

/// Talks to the Raspberry Pi on the robot over the local network.
///
/// The Pi must be on the same Wi-Fi as the iPad and expose:
///   GET  /status       -> 200 when the robot is ready
///   POST /scan/start   -> 200 when the robot starts exploring
class RobotService {
  static const int port = 8080;

  /// Fallback address, used only when no address was found over Bluetooth.
  static const String defaultBaseUrl = 'http://192.168.137.115:$port';
  static const Duration _timeout = Duration(seconds: 5);

  final String baseUrl;
  final http.Client _client;

  RobotService({this.baseUrl = defaultBaseUrl, http.Client? client})
      : _client = client ?? http.Client();

  /// Returns true if the Pi answers and says it is ready. Tries a few times
  /// because the Pi's server can take a moment after it joins the Wi-Fi.
  Future<bool> connect({int attempts = 4}) async {
    for (int i = 0; i < attempts; i++) {
      if (await _call(() => _client.get(Uri.parse('$baseUrl/status')))) {
        return true;
      }
      if (i < attempts - 1) await Future.delayed(const Duration(seconds: 2));
    }
    return false;
  }

  /// Tells the robot to start exploring. Returns true if it accepted.
  Future<bool> startScan() =>
      _call(() => _client.post(Uri.parse('$baseUrl/scan/start')));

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
