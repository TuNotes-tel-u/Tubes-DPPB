import 'package:shared_preferences/shared_preferences.dart';

/// Penyimpanan token login di perangkat (shared_preferences).
class TokenStorage {
  static const _accessKey = 'access_token';
  static const _refreshKey = 'refresh_token';

  static Future<String?> accessToken() async =>
      (await SharedPreferences.getInstance()).getString(_accessKey);

  static Future<String?> refreshToken() async =>
      (await SharedPreferences.getInstance()).getString(_refreshKey);

  static Future<void> save({
    required String accessToken,
    required String refreshToken,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_accessKey, accessToken);
    await prefs.setString(_refreshKey, refreshToken);
  }

  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_accessKey);
    await prefs.remove(_refreshKey);
  }
}
