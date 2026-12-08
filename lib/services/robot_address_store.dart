import 'package:shared_preferences/shared_preferences.dart';

/// Remembers the robot's address (e.g. http://192.168.137.20:8080) and the
/// last robot ID used, so the app can find it again after a restart.
class RobotAddressStore {
  static const String _key = 'robot_base_url';
  static const String _idKey = 'robot_id';

  Future<String?> load() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString(_key);
  }

  Future<void> save(String baseUrl) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, baseUrl);
  }

  /// The robot ID that was verified last time, or '' if there is none.
  Future<String> loadRobotId() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString(_idKey) ?? '';
  }

  Future<void> saveRobotId(String robotId) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(_idKey, robotId);
  }
}
