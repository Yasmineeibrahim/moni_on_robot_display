import 'package:shared_preferences/shared_preferences.dart';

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

  Future<String> loadRobotId() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString(_idKey) ?? '';
  }

  Future<void> saveRobotId(String robotId) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(_idKey, robotId);
  }
}
