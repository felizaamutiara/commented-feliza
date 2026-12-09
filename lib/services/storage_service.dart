
import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static const String _tokenKey = 'access_token';
  static const String _expiryKey = 'token_expiry';
  static const String _roleKey = 'user_role';
  static const String _localUserIdKey = 'local_user_id';

  // Menyimpan sesi User DummyJSON.
  static Future<void> saveToken(
    String token, {
    int expiresInMins = 30,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    final expiryTime = DateTime.now()
        .add(Duration(minutes: expiresInMins))
        .millisecondsSinceEpoch;

    await prefs.setString(_tokenKey, token);
    await prefs.setInt(_expiryKey, expiryTime);
    await prefs.setString(_roleKey, 'user');
    await prefs.remove(_localUserIdKey);
  }

  // Menyimpan sesi User lokal.
  static Future<void> saveLocalUserSession({
    required int userId,
    int expiresInMins = 30,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    final expiryTime = DateTime.now()
        .add(Duration(minutes: expiresInMins))
        .millisecondsSinceEpoch;

    await prefs.setInt(_localUserIdKey, userId);
    await prefs.setInt(_expiryKey, expiryTime);
    await prefs.setString(_roleKey, 'local_user');
    await prefs.remove(_tokenKey);
  }

  // Menyimpan sesi Admin.
  static Future<void> saveAdminSession({
    int expiresInMins = 30,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    final expiryTime = DateTime.now()
        .add(Duration(minutes: expiresInMins))
        .millisecondsSinceEpoch;

    await prefs.setInt(_expiryKey, expiryTime);
    await prefs.setString(_roleKey, 'admin');
    await prefs.remove(_tokenKey);
    await prefs.remove(_localUserIdKey);
  }

  // Memeriksa role dan masa berlaku sesi.
  static Future<String?> getRole() async {
    final prefs = await SharedPreferences.getInstance();

    final role = prefs.getString(_roleKey);
    final expiry = prefs.getInt(_expiryKey);

    if (role == null || expiry == null) {
      return null;
    }

    final expiryTime =
        DateTime.fromMillisecondsSinceEpoch(expiry);

    if (DateTime.now().isAfter(expiryTime)) {
      await removeToken();
      return null;
    }

    if (role == 'user') {
      final token = prefs.getString(_tokenKey);

      if (token == null || token.isEmpty) {
        await removeToken();
        return null;
      }
    }

    if (role == 'local_user') {
      final userId = prefs.getInt(_localUserIdKey);

      if (userId == null) {
        await removeToken();
        return null;
      }
    }

    if (role != 'user' &&
        role != 'local_user' &&
        role != 'admin') {
      await removeToken();
      return null;
    }

    return role;
  }

  // Mengambil token User DummyJSON.
  static Future<String?> getToken() async {
    final role = await getRole();

    if (role != 'user') {
      return null;
    }

    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  // Mengambil ID User lokal.
  static Future<int?> getLocalUserId() async {
    final role = await getRole();

    if (role != 'local_user') {
      return null;
    }

    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_localUserIdKey);
  }

  // Memeriksa status login.
  static Future<bool> isLoggedIn() async {
    final role = await getRole();

    return role == 'user' ||
        role == 'local_user' ||
        role == 'admin';
  }

  // Menghapus sesi saat logout.
  static Future<void> removeToken() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove(_tokenKey);
    await prefs.remove(_expiryKey);
    await prefs.remove(_roleKey);
    await prefs.remove(_localUserIdKey);
  }
}
