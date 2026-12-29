import 'package:shared_preferences/shared_preferences.dart';

/// Saved session reports on this phone only, newest first.
class SessionStore {
  static const String _key = 'sessions';
  static const int limit = 50;

  static Future<List<String>> all() async =>
      (await SharedPreferences.getInstance()).getStringList(_key) ?? const [];

  static Future<void> add(String report, DateTime time) async {
    final entry = '${time.toString().substring(0, 16)}\n$report';
    final sessions = [entry, ...await all()].take(limit).toList();
    await (await SharedPreferences.getInstance())
        .setStringList(_key, sessions);
  }
}
