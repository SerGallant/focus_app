import 'package:shared_preferences/shared_preferences.dart';

class TokenService {
  static const _kKey = 'game_tokens_v1';

  static Future<int> getTokens() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_kKey) ?? 0;
  }

  static Future<int> addTokens(int delta) async {
    final prefs = await SharedPreferences.getInstance();
    final current = prefs.getInt(_kKey) ?? 0;
    final next = current + delta;
    await prefs.setInt(_kKey, next);
    return next;
  }

  static Future<void> reset() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_kKey, 0);
  }
}
