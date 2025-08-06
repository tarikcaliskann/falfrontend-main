import 'package:shared_preferences/shared_preferences.dart';

class FalStorageService {
  static const _key = 'fal_gecmisi';

  static Future<void> saveFal(String text) async {
    final prefs = await SharedPreferences.getInstance();
    final existing = prefs.getStringList(_key) ?? [];
    existing.add(text);
    await prefs.setStringList(_key, existing);
  }

  static Future<List<String>> getFallar() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_key) ?? [];
  }

  static Future<void> clearHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}
