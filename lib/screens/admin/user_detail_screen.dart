
import 'package:flutter/material.dart';

class UserDetailScreen extends StatelessWidget {
  final Map<String, dynamic> user;

  const UserDetailScreen({
    super.key,
    required this.user,
  });

  static const Color pink = Color(0xFFD66B91);

  @override
  Widget build(BuildContext context) {
    final name = (user['fullName'] ?? '').toString();
    final username = (user['username'] ?? '').toString();
    final email = (user['email'] ?? '').toString();
    final image = (user['image'] ?? '').toString();

    return Scaffold(
      backgroundColor: const Color(0xFFFFFAFC),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFFE8EF),
        iconTheme: const IconThemeData(color: pink),
        title: const Text(
          'Detail Pengguna',
          style: TextStyle(
            color: pink,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 550),
            child: Card(
              color: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: Padding(
                padding: const EdgeInsets.all(25),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 55,
                      backgroundColor: const Color(0xFFFFE8EF),
                      child: image.isNotEmpty
                          ? ClipOval(
                              child: Image.network(
                                image,
                                width: 110,
                                height: 110,
                                fit: BoxFit.cover,
                                errorBuilder: (
                                  context,
                                  error,
                                  stackTrace,
                                ) {
                                  return const Icon(
                                    Icons.person,
                                    color: pink,
                                    size: 55,
                                  );
                                },
                              ),
                            )
                          : const Icon(
                              Icons.person,
                              color: pink,
                              size: 55,
                            ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      name,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '@$username',
                      style: const TextStyle(
                        color: Colors.grey,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 25),
                    const Divider(),
                    const SizedBox(height: 15),
                    _detailItem(
                      icon: Icons.badge_outlined,
                      label: 'Nama Lengkap',
                      value: name,
                    ),
                    _detailItem(
                      icon: Icons.alternate_email,
                      label: 'Username',
                      value: username,
                    ),
                    _detailItem(
                      icon: Icons.email_outlined,
                      label: 'Email',
                      value: email,
                    ),
                    _detailItem(
                      icon: Icons.verified_user_outlined,
                      label: 'Status Akun',
                      value: 'User',
                    ),
                    const SizedBox(height: 20),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(13),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF3F7),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Row(
                        children: [
                          Icon(
                            Icons.visibility_outlined,
                            color: pink,
                          ),
                          SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Admin hanya dapat melihat informasi profil pengguna.',
                              style: TextStyle(fontSize: 12),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _detailItem({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: pink),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 4),
                SelectableText(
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
}
