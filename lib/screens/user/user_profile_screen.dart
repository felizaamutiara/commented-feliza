
import 'package:flutter/material.dart';

import '../../models/user_model.dart';
import '../../services/profile_service.dart';
import 'edit_profile_screen.dart';

class UserProfileScreen extends StatefulWidget {
  const UserProfileScreen({super.key});

  @override
  State<UserProfileScreen> createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends State<UserProfileScreen> {
  static const Color pink = Color(0xFFD66B91);

  UserModel? user;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  Future<void> loadProfile() async {
    try {
      final data = await ProfileService.getProfile();

      if (!mounted) return;

      setState(() {
        user = data;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() => isLoading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memuat profil: $e')),
      );
    }
  }

  Future<void> openEditProfile() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const EditProfileScreen(),
      ),
    );

    if (result == true) {
      setState(() => isLoading = true);
      await loadProfile();
    }
  }

  Widget profileItem({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFFFE1EB)),
      ),
      child: Row(
        children: [
          Icon(icon, color: pink, size: 23),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  value.isEmpty ? '-' : value,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFFAFC),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFFE8EF),
        iconTheme: const IconThemeData(color: pink),
        title: const Text(
          'Profil User',
          style: TextStyle(
            color: pink,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(color: pink),
            )
          : user == null
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('Profil gagal dimuat.'),
                      TextButton(
                        onPressed: loadProfile,
                        child: const Text('Coba lagi'),
                      ),
                    ],
                  ),
                )
              : Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 600),
                    child: ListView(
                      padding: const EdgeInsets.all(20),
                      children: [
                        const SizedBox(height: 15),
                        Center(
                          child: CircleAvatar(
                            radius: 55,
                            backgroundColor: const Color(0xFFFFE1EB),
                            backgroundImage: user!.image.isNotEmpty
                                ? NetworkImage(user!.image)
                                : null,
                            child: user!.image.isEmpty
                                ? const Icon(
                                    Icons.person,
                                    color: pink,
                                    size: 55,
                                  )
                                : null,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Center(
                          child: Text(
                            user!.fullName,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(height: 5),
                        Center(
                          child: Text(
                            '@${user!.username}',
                            style: const TextStyle(color: Colors.grey),
                          ),
                        ),
                        const SizedBox(height: 30),
                        profileItem(
                          icon: Icons.person_outline,
                          title: 'Nama Depan',
                          value: user!.firstName,
                        ),
                        profileItem(
                          icon: Icons.person_outline,
                          title: 'Nama Belakang',
                          value: user!.lastName,
                        ),
                        profileItem(
                          icon: Icons.alternate_email,
                          title: 'Username',
                          value: user!.username,
                        ),
                        profileItem(
                          icon: Icons.email_outlined,
                          title: 'Email',
                          value: user!.email,
                        ),
                        profileItem(
                          icon: Icons.image_outlined,
                          title: 'Foto Profil',
                          value: user!.image,
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          height: 48,
                          child: ElevatedButton.icon(
                            onPressed: openEditProfile,
                            icon: const Icon(Icons.edit),
                            label: const Text('Edit Profil'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: pink,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
    );
  }
}
