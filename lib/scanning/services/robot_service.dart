import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:moni_on_robot_display/models/map_picture.dart';
import 'package:moni_on_robot_display/scanning/models/map_readiness.dart';
import 'package:moni_on_robot_display/scanning/services/map_image_cleaner.dart';

class RobotService {
  static const int port = 8080;

  static const String defaultBaseUrl = 'http://192.168.137.115:$port';
  static const Duration _timeout = Duration(seconds: 2);

  final String baseUrl;
  final http.Client _client;

  RobotService({this.baseUrl = defaultBaseUrl, http.Client? client})
      : _client = client ?? http.Client();

  Future<bool> connect({int attempts = 4}) async {
    for (int i = 0; i < attempts; i++) {
      if (await _call(() => _client.get(Uri.parse('$baseUrl/state')))) {
        return true;
      }
      if (i < attempts - 1) await Future.delayed(const Duration(seconds: 2));
    }
    return false;
  }

  Future<bool> sendNav(Map<String, dynamic> command) {
    final Uri uri = Uri.parse('$baseUrl/nav')
        .replace(queryParameters: {'c': jsonEncode(command)});
    return _call(() => _client.get(uri));
  }

  Future<bool> stop() =>
      _call(() => _client.get(Uri.parse('$baseUrl/stop?all=1')));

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

  Future<Uint8List?> fetchMapPng() async {
    try {
      final http.Response response =
          await _client.get(Uri.parse('$baseUrl/map.png')).timeout(_timeout);
      return response.statusCode == 200 ? response.bodyBytes : null;
    } catch (_) {
      return null;
    }
  }

  Future<Object?> fetchJson(String path) async {
    try {
      final http.Response response =
          await _client.get(Uri.parse('$baseUrl$path')).timeout(_timeout);
      return response.statusCode == 200 ? jsonDecode(response.body) : null;
    } catch (_) {
      return null;
    }
  }

  Future<bool> downloadTo(
    String url,
    File file, {
    void Function(double progress)? onProgress,
  }) async {
    final File partial = File('${file.path}.part');
    IOSink? sink;
    try {
      final http.StreamedResponse response = await _client
          .send(http.Request('GET', Uri.parse(url)))
          .timeout(const Duration(seconds: 20));
      if (response.statusCode != 200) return false;
      final int? total = response.contentLength;
      int received = 0;
      sink = partial.openWrite();
      await for (final List<int> chunk
          in response.stream.timeout(const Duration(seconds: 30))) {
        sink.add(chunk);
        received += chunk.length;
        if (total != null && total > 0) onProgress?.call(received / total);
      }
      await sink.close();
      sink = null;
      if (received == 0) return false;
      if (await file.exists()) await file.delete();
      await partial.rename(file.path);
      return true;
    } catch (_) {
      await sink?.close();
      if (await partial.exists()) await partial.delete();
      return false;
    }
  }

  Future<bool> exists(String path) async {
    try {
      final http.Response response =
          await _client.head(Uri.parse('$baseUrl$path')).timeout(_timeout);
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  Future<List<Map<String, dynamic>>> fetchScans() async {
    for (final String path in const ['/scans', '/scans.json']) {
      final Object? json = await fetchJson(path);
      final Object? list = json is Map ? json['scans'] : json;
      if (list is List) {
        return [
          for (final Object? scan in list)
            if (scan is Map<String, dynamic> && scan['name'] is String) scan,
        ];
      }
    }
    return const [];
  }

  Future<Map<String, dynamic>?> fetchScan({String? name}) async {
    final List<Map<String, dynamic>> scans = await fetchScans();
    if (scans.isEmpty) return null;
    if (name != null) {
      for (final Map<String, dynamic> scan in scans) {
        if (scan['name'] == name) return scan;
      }
      return null;
    }
    String stamp(Map<String, dynamic> scan) {
      final String scanName = scan['name'] as String;
      return RegExp(r'\d{8}_\d{4,6}').firstMatch(scanName)?.group(0) ?? scanName;
    }

    return scans.reduce((a, b) => stamp(b).compareTo(stamp(a)) > 0 ? b : a);
  }

  Future<MapReadiness> ensureMap({
    Duration timeout = const Duration(seconds: 90),
    bool alwaysNew = false,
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
        if (!alwaysNew && (state == 'ask' || state == 'newspace')) {
          return MapReadiness.needsAnswer;
        }
        if (!accepted &&
            (state == 'nomatch' ||
                (alwaysNew && (state == 'ask' || state == 'newspace')))) {
          askedForNewMap = true;
          accepted = await sendNav({
            'cmd': 'whereami_answer',
            'a': 'new',
            'name': _newMapName(),
          });
        }
      }
      await Future.delayed(const Duration(seconds: 1));
    }
    return MapReadiness.unreachable;
  }

  static String _newMapName() {
    final DateTime now = DateTime.now();
    String two(int n) => n.toString().padLeft(2, '0');
    return 'Scan ${now.year}-${two(now.month)}-${two(now.day)} '
        '${two(now.hour)}.${two(now.minute)}';
  }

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
