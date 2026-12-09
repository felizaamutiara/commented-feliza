
import 'package:shared_preferences/shared_preferences.dart';

class AdminProfileService {
  static const String _nameKey = 'admin_full_name';
  static const String _usernameKey = 'admin_username';
  static const String _emailKey = 'admin_email';
  static const String _imageKey = 'admin_image';

  // Mengambil data profil Admin
  static Future<Map<String, String>> getProfile() async {
    final prefs = await SharedPreferences.getInstance();

    return {
      'fullName':
          prefs.getString(_nameKey) ?? 'Administrator',
      'username':
          prefs.getString(_usernameKey) ?? 'admincommented',
      'email':
          prefs.getString(_emailKey) ?? '',
      'image':
          prefs.getString(_imageKey) ?? '',
    };
  }

  // Menyimpan perubahan profil Admin
  static Future<void> updateProfile({
    required String fullName,
    required String username,
    required String email,
    required String image,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(_nameKey, fullName);
    await prefs.setString(_usernameKey, username);
    await prefs.setString(_emailKey, email);
    await prefs.setString(_imageKey, image);
  }
}
