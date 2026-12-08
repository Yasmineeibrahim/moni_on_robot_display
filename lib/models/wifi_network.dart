/// One Wi-Fi network the robot can see.
class WifiNetwork {
  final String ssid;

  /// Signal strength in dBm (about -30 is very strong, -90 is barely there).
  final int dbm;

  /// True when the network needs a password.
  final bool lock;

  const WifiNetwork(
      {required this.ssid, required this.dbm, required this.lock});

  /// Signal strength as 1..4 bars.
  int get bars {
    if (dbm >= -50) return 4;
    if (dbm >= -60) return 3;
    if (dbm >= -70) return 2;
    return 1;
  }

  /// Reads one entry of the robot's JSON list. Returns null if it is unusable.
  static WifiNetwork? fromJson(Object? json) {
    if (json is! Map) return null;
    final Object? ssid = json['ssid'];
    if (ssid is! String || ssid.isEmpty) return null;
    final Object? dbm = json['dbm'];
    return WifiNetwork(
      ssid: ssid,
      dbm: dbm is num ? dbm.round() : -100,
      lock: json['lock'] != false,
    );
  }
}
