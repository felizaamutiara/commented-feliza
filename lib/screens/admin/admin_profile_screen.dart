
import 'package:flutter/material.dart';

import '../../services/admin_profile_service.dart';
import 'edit_profile_screen.dart';

class AdminProfileScreen extends StatefulWidget {
  const AdminProfileScreen({super.key});

  @override
  State<AdminProfileScreen> createState() => _AdminProfileScreenState();
}

class _AdminProfileScreenState extends State<AdminProfileScreen> {
  static const Color pink = Color(0xFFD66B91);

  Map<String, String>? profile;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  Future<void> loadProfile() async {
    final data = await AdminProfileService.getProfile();

    if (!mounted) return;

    setState(() {
      profile = data;
      isLoading = false;
    });
  }

  Future<void> openEditProfile() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const EditAdminProfileScreen(),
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
        title: const Text(
          'Profil Admin',
          style: TextStyle(
            color: pink,
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: const IconThemeData(color: pink),
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(color: pink),
            )
          : profile == null
              ? const Center(
                  child: Text('Profil gagal dimuat.'),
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
                            backgroundImage:
                                profile!['image']!.isNotEmpty
                                    ? NetworkImage(profile!['image']!)
                                    : null,
                            child: profile!['image']!.isEmpty
                                ? const Icon(
                                    Icons.admin_panel_settings,
                                    color: pink,
                                    size: 55,
                                  )
                                : null,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Center(
                          child: Text(
                            profile!['fullName']!,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(height: 5),
                        Center(
                          child: Text(
                            '@${profile!['username']}',
                            style: const TextStyle(
                              color: Colors.grey,
                            ),
                          ),
                        ),
                        const SizedBox(height: 30),
                        profileItem(
                          icon: Icons.person_outline,
                          title: 'Nama Lengkap',
                          value: profile!['fullName']!,
                        ),
                        profileItem(
                          icon: Icons.alternate_email,
                          title: 'Username',
                          value: profile!['username']!,
                        ),
                        profileItem(
                          icon: Icons.email_outlined,
                          title: 'Email',
                          value: profile!['email']!,
                        ),
                        profileItem(
                          icon: Icons.image_outlined,
                          title: 'Foto Profil',
                          value: profile!['image']!.isEmpty
                              ? 'Belum menggunakan foto'
                              : profile!['image']!,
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
