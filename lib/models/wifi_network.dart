class WifiNetwork {
  final String ssid;

  final int dbm;

  final bool lock;

  const WifiNetwork(
      {required this.ssid, required this.dbm, required this.lock});

  int get bars {
    if (dbm >= -50) return 4;
    if (dbm >= -60) return 3;
    if (dbm >= -70) return 2;
    return 1;
  }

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
