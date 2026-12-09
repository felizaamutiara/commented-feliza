
import 'api_service.dart';
import 'storage_service.dart';

class AuthService {
  // Login menggunakan akun DummyJSON
  static Future<Map<String, dynamic>> login({
    required String username,
    required String password,
  }) async {
    final response = await ApiService.post(
      '/auth/login',
      body: {
        'username': username,
        'password': password,
        'expiresInMins': 30,
      },
    );

    final data = Map<String, dynamic>.from(response);

    final token = data['accessToken'];

    if (token == null || token.toString().isEmpty) {
      throw Exception('Token login tidak ditemukan.');
    }

    // Simpan token ke SharedPreferences
    await StorageService.saveToken(
      token.toString(),
      expiresInMins: (data['expiresInMins'] as num?)?.toInt() ?? 30,
    );

    return data;
  }

  // Mengambil profil pengguna berdasarkan token
  static Future<Map<String, dynamic>> getCurrentUser() async {
    final token = await StorageService.getToken();

    if (token == null) {
      throw Exception('Sesi login tidak ditemukan.');
    }

    final response = await ApiService.get(
      '/auth/me',
      token: token,
    );

    return Map<String, dynamic>.from(response);
  }

  // Logout dan hapus token
  static Future<void> logout() async {
    await StorageService.removeToken();
  }
}
