
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/user_model.dart';
import 'api_service.dart';
import 'storage_service.dart';
import 'user_account_service.dart';

class ProfileService {
  static String _profileKey(int userId) =>
      'edited_user_profile_$userId';

  // Mengubah akun lokal menjadi UserModel.
  static UserModel _localUserToModel(
    Map<String, dynamic> user,
  ) {
    final fullName = (user['fullName'] ?? '').toString().trim();
    final nameParts = fullName.split(' ');

    final firstName = nameParts.isNotEmpty ? nameParts.first : '';
    final lastName = nameParts.length > 1
        ? nameParts.sublist(1).join(' ')
        : '';

    return UserModel(
      id: (user['id'] as num).toInt(),
      firstName: firstName,
      lastName: lastName,
      username: (user['username'] ?? '').toString(),
      email: (user['email'] ?? '').toString(),
      image: (user['image'] ?? '').toString(),
    );
  }

  // GET: Mengambil profil pengguna.
  static Future<UserModel> getProfile() async {
    final role = await StorageService.getRole();

    if (role == 'local_user') {
      final userId = await StorageService.getLocalUserId();

      if (userId == null) {
        throw Exception('Sesi pengguna tidak ditemukan.');
      }

      final user = await UserAccountService.getUserById(userId);

      if (user == null) {
        throw Exception('Data pengguna tidak ditemukan.');
      }

      return _localUserToModel(user);
    }

    final token = await StorageService.getToken();

    if (token == null) {
      throw Exception('Token tidak ditemukan. Silakan login kembali.');
    }

    // Ambil profil terbaru dari API.
    final response = await ApiService.get(
      '/auth/me',
      token: token,
    );

    final apiUser = UserModel.fromJson(
      Map<String, dynamic>.from(response),
    );

    // Periksa cache berdasarkan ID akun.
    final prefs = await SharedPreferences.getInstance();
    final savedProfile = prefs.getString(
      _profileKey(apiUser.id),
    );

    if (savedProfile != null) {
      return UserModel.fromJson(
        Map<String, dynamic>.from(
          jsonDecode(savedProfile),
        ),
      );
    }

    return apiUser;
  }

  // PUT: Memperbarui profil pengguna.
  static Future<UserModel> updateProfile({
    required int id,
    required String firstName,
    required String lastName,
    required String email,
    required String username,
    String image = '',
  }) async {
    final role = await StorageService.getRole();

    if (role == 'local_user') {
      final fullName = '$firstName $lastName'.trim();

      await UserAccountService.updateUserProfile(
        id: id,
        fullName: fullName,
        username: username,
        email: email,
        image: image,
      );

      return UserModel(
        id: id,
        firstName: firstName,
        lastName: lastName,
        username: username,
        email: email,
        image: image,
      );
    }

    final token = await StorageService.getToken();

    if (token == null) {
      throw Exception('Token tidak ditemukan.');
    }

    await ApiService.put(
      '/users/$id',
      token: token,
      body: {
        'firstName': firstName,
        'lastName': lastName,
        'email': email,
        'username': username,
        'image': image,
      },
    );

    final updatedUser = UserModel(
      id: id,
      firstName: firstName,
      lastName: lastName,
      username: username,
      email: email,
      image: image,
    );

    // Simpan cache sesuai ID akun.
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(
      _profileKey(id),
      jsonEncode(updatedUser.toJson()),
    );

    return updatedUser;
  }
}
