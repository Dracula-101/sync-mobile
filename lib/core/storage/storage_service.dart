import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  StorageService._(this._prefs);

  final SharedPreferences _prefs;

  static Future<StorageService> create() async {
    final prefs = await SharedPreferences.getInstance();
    return StorageService._(prefs);
  }

  static const _keyAccessToken = 'access_token';
  static const _keyRefreshToken = 'refresh_token';
  static const _keyTokenExpiry = 'token_expiry';
  static const _keyTheme = 'theme';

  // Access token
  String? getAccessToken() => _prefs.getString(_keyAccessToken);
  Future<void> setAccessToken(String token) =>
      _prefs.setString(_keyAccessToken, token);

  // Refresh token
  String? getRefreshToken() => _prefs.getString(_keyRefreshToken);
  Future<void> setRefreshToken(String token) =>
      _prefs.setString(_keyRefreshToken, token);

  // Token expiry (milliseconds since epoch)
  int? getTokenExpiry() => _prefs.getInt(_keyTokenExpiry);
  Future<void> setTokenExpiry(int expiryMs) =>
      _prefs.setInt(_keyTokenExpiry, expiryMs);

  // Theme
  String? getTheme() => _prefs.getString(_keyTheme);
  Future<void> setTheme(String theme) => _prefs.setString(_keyTheme, theme);

  bool isTokenValid() {
    final token = getAccessToken();
    final expiry = getTokenExpiry();
    if (token == null || token.isEmpty) return false;
    if (expiry == null) return true; // assume valid if no expiry stored
    return DateTime.now().millisecondsSinceEpoch < expiry;
  }

  Future<void> clearTokens() async {
    await _prefs.remove(_keyAccessToken);
    await _prefs.remove(_keyRefreshToken);
    await _prefs.remove(_keyTokenExpiry);
  }

  Future<void> clearAll() async {
    await _prefs.clear();
  }
}
