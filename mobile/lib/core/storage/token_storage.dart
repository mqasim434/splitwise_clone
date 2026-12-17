import 'package:shared_preferences/shared_preferences.dart';

class TokenStorage {
  static const _key = 'auth_token';

  String? _memory;

  Future<void> save(String token) async {
    _memory = token;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, token);
  }

  Future<String?> read() async {
    if (_memory != null && _memory!.isNotEmpty) return _memory;
    final prefs = await SharedPreferences.getInstance();
    _memory = prefs.getString(_key);
    return _memory;
  }

  Future<void> clear() async {
    _memory = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}
