import 'package:shared_preferences/shared_preferences.dart';

class TestModeService {
  static const _kKey = 'test_mode_v1';

  static Future<bool> get() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_kKey) ?? true; // default ON while testing
  }

  static Future<void> set(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kKey, value);
  }
}
