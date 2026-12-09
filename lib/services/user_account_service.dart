
import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UserAccountService {
  static const String _usersKey = 'registered_users';

  static String _hashPassword(String password) {
    return sha256.convert(utf8.encode(password)).toString();
  }

  static Future<List<Map<String, dynamic>>> getUsers() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(_usersKey);

    if (data == null || data.isEmpty) return [];

    final decoded = jsonDecode(data) as List;

    return decoded
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }

  static Future<void> _saveUsers(
    List<Map<String, dynamic>> users,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_usersKey, jsonEncode(users));
  }

  static Future<void> registerUser({
    required String fullName,
    required String username,
    required String email,
    required String password,
  }) async {
    final users = await getUsers();

    final normalizedUsername = username.trim().toLowerCase();
    final normalizedEmail = email.trim().toLowerCase();

    final duplicate = users.any((user) {
      return user['username'].toString().toLowerCase() ==
              normalizedUsername ||
          user['email'].toString().toLowerCase() ==
              normalizedEmail;
    });

    if (duplicate) {
      throw Exception('Username atau email sudah terdaftar.');
    }

    final newUser = {
      'id': DateTime.now().millisecondsSinceEpoch,
      'fullName': fullName.trim(),
      'username': username.trim(),
      'email': email.trim(),
      'passwordHash': _hashPassword(password),
      'image': '',
      'role': 'user',
    };

    users.add(newUser);
    await _saveUsers(users);
  }

  static Future<Map<String, dynamic>?> authenticateUser({
    required String username,
    required String password,
  }) async {
    final users = await getUsers();
    final normalizedUsername = username.trim().toLowerCase();
    final passwordHash = _hashPassword(password);

    for (final user in users) {
      if (user['username'].toString().toLowerCase() ==
              normalizedUsername &&
          user['passwordHash'] == passwordHash) {
        return user;
      }
    }

    return null;
  }

  static Future<bool> hasUsername(String username) async {
    final users = await getUsers();
    final normalized = username.trim().toLowerCase();

    return users.any(
      (user) =>
          user['username'].toString().toLowerCase() == normalized,
    );
  }

  static Future<Map<String, dynamic>?> getUserById(
    int id,
  ) async {
    final users = await getUsers();

    for (final user in users) {
      if (user['id'] == id) {
        return user;
      }
    }

    return null;
  }

  static Future<void> updateUserProfile({
    required int id,
    required String fullName,
    required String username,
    required String email,
    required String image,
  }) async {
    final users = await getUsers();

    final normalizedUsername = username.trim().toLowerCase();
    final normalizedEmail = email.trim().toLowerCase();

    final duplicate = users.any((user) {
      if (user['id'] == id) return false;

      return user['username'].toString().toLowerCase() ==
              normalizedUsername ||
          user['email'].toString().toLowerCase() ==
              normalizedEmail;
    });

    if (duplicate) {
      throw Exception('Username atau email sudah digunakan akun lain.');
    }

    final index = users.indexWhere(
      (user) => user['id'] == id,
    );

    if (index == -1) {
      throw Exception('Data pengguna tidak ditemukan.');
    }

    users[index]['fullName'] = fullName.trim();
    users[index]['username'] = username.trim();
    users[index]['email'] = email.trim();
    users[index]['image'] = image;

    await _saveUsers(users);
  }
}
