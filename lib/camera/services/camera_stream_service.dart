import 'dart:typed_data';

import 'package:http/http.dart' as http;

class CameraStreamService {
  static const Duration _timeout = Duration(seconds: 5);
  static const int _maxBuffer = 4 * 1024 * 1024;

  http.Client? _client;

  Stream<Uint8List> frames(String baseUrl) async* {
    final http.Client client = http.Client();
    _client = client;
    try {
      final http.StreamedResponse response = await client
          .send(http.Request('GET', Uri.parse('$baseUrl/stream.mjpg?src=rgb')))
          .timeout(_timeout);
      if (response.statusCode != 200) return;

      final List<int> buffer = [];
      await for (final List<int> chunk in response.stream.timeout(_timeout)) {
        buffer.addAll(chunk);
        Uint8List? latest;
        while (true) {
          final int start = _marker(buffer, 0xD8, 0);
          if (start < 0) break;
          final int end = _marker(buffer, 0xD9, start + 2);
          if (end < 0) break;
          latest = Uint8List.fromList(buffer.sublist(start, end + 2));
          buffer.removeRange(0, end + 2);
        }
        if (latest != null) yield latest;
        if (buffer.length > _maxBuffer) buffer.clear();
      }
    } finally {
      client.close();
    }
  }

  int _marker(List<int> bytes, int code, int from) {
    for (int i = from; i < bytes.length - 1; i++) {
      if (bytes[i] == 0xFF && bytes[i + 1] == code) return i;
    }
    return -1;
  }

  void close() => _client?.close();
}
