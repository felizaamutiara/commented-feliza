
import 'package:flutter/material.dart';
import '../../services/user_account_service.dart';
import 'user_detail_screen.dart';

class UserManagementScreen extends StatefulWidget {
  const UserManagementScreen({super.key});

  @override
  State<UserManagementScreen> createState() =>
      _UserManagementScreenState();
}

class _UserManagementScreenState extends State<UserManagementScreen> {
  static const Color pink = Color(0xFFD66B91);

  final TextEditingController searchController =
      TextEditingController();

  List<Map<String, dynamic>> users = [];
  bool isLoading = true;
  String searchQuery = '';

  @override
  void initState() {
    super.initState();
    loadUsers();
  }

  Future<void> loadUsers() async {
    setState(() => isLoading = true);

    try {
      final result = await UserAccountService.getUsers();

      if (!mounted) return;

      setState(() {
        users = result
            .where((user) => user['role'] == 'user')
            .toList();
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() => isLoading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memuat pengguna: $e')),
      );
    }
  }

  List<Map<String, dynamic>> get filteredUsers {
    final query = searchQuery.trim().toLowerCase();

    if (query.isEmpty) return users;

    return users.where((user) {
      final fullName =
          (user['fullName'] ?? '').toString().toLowerCase();
      final username =
          (user['username'] ?? '').toString().toLowerCase();
      final email =
          (user['email'] ?? '').toString().toLowerCase();

      return fullName.contains(query) ||
          username.contains(query) ||
          email.contains(query);
    }).toList();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final displayedUsers = filteredUsers;

    return Scaffold(
      backgroundColor: const Color(0xFFFFFAFC),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFFE8EF),
        title: const Text(
          'Manajemen User',
          style: TextStyle(
            color: pink,
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: const IconThemeData(color: pink),
        actions: [
          IconButton(
            onPressed: isLoading ? null : loadUsers,
            icon: const Icon(Icons.refresh),
            tooltip: 'Muat ulang',
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 850),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFE8EF),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.groups,
                            color: pink,
                            size: 40,
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Data Pengguna',
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: pink,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  'Total pengguna terdaftar: ${users.length}',
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    TextField(
                      controller: searchController,
                      onChanged: (value) {
                        setState(() => searchQuery = value);
                      },
                      decoration: InputDecoration(
                        hintText: 'Cari nama, username, atau email...',
                        prefixIcon: const Icon(
                          Icons.search,
                          color: pink,
                        ),
                        suffixIcon: searchQuery.isNotEmpty
                            ? IconButton(
                                onPressed: () {
                                  searchController.clear();
                                  setState(() => searchQuery = '');
                                },
                                icon: const Icon(Icons.close),
                              )
                            : null,
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(
                            color: Color(0xFFF2D5DF),
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(
                            color: Color(0xFFF2D5DF),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: isLoading
                    ? const Center(
                        child: CircularProgressIndicator(color: pink),
                      )
                    : displayedUsers.isEmpty
                        ? Center(
                            child: Text(
                              users.isEmpty
                                  ? 'Belum ada pengguna terdaftar.'
                                  : 'Pengguna tidak ditemukan.',
                              style: const TextStyle(
                                color: Colors.grey,
                              ),
                            ),
                          )
                        : RefreshIndicator(
                            onRefresh: loadUsers,
                            child: ListView.builder(
                              padding: const EdgeInsets.fromLTRB(
                                16, 0, 16, 20,
                              ),
                              itemCount: displayedUsers.length,
                              itemBuilder: (context, index) {
                                final user = displayedUsers[index];

                                final name =
                                    (user['fullName'] ?? '').toString();
                                final username =
                                    (user['username'] ?? '').toString();
                                final email =
                                    (user['email'] ?? '').toString();
                                final image =
                                    (user['image'] ?? '').toString();

                                return Card(
                                  color: Colors.white,
                                  margin: const EdgeInsets.only(
                                    bottom: 12,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius:
                                        BorderRadius.circular(14),
                                  ),
                                  child: ListTile(
                                    contentPadding:
                                        const EdgeInsets.all(14),
                                    leading: CircleAvatar(
                                      radius: 25,
                                      backgroundColor:
                                          const Color(0xFFFFE8EF),
                                      child: image.isNotEmpty
                                          ? ClipOval(
                                              child: Image.network(
                                                image,
                                                width: 50,
                                                height: 50,
                                                fit: BoxFit.cover,
                                                errorBuilder: (
                                                  context,
                                                  error,
                                                  stackTrace,
                                                ) {
                                                  return const Icon(
                                                    Icons.person,
                                                    color: pink,
                                                  );
                                                },
                                              ),
                                            )
                                          : const Icon(
                                              Icons.person,
                                              color: pink,
                                            ),
                                    ),
                                    title: Text(
                                      name,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    subtitle: Padding(
                                      padding: const EdgeInsets.only(
                                        top: 5,
                                      ),
                                      child: Text(
                                        '@$username\n$email',
                                      ),
                                    ),
                                    isThreeLine: true,
                                    trailing: const Icon(
                                      Icons.chevron_right,
                                      color: pink,
                                    ),
                                    onTap: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) =>
                                              UserDetailScreen(
                                            user: user,
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                );
                              },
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
