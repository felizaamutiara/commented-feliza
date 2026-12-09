
import 'package:flutter/material.dart';

import '../services/storage_service.dart';
import '../services/auth_service.dart';
import '../services/user_account_service.dart';
import 'login_screen.dart';
import 'user/user_home_screen.dart';
import 'admin/admin_home_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkSession();
  }

  Future<void> _checkSession() async {
    await Future.delayed(const Duration(seconds: 2));

    if (!mounted) return;

    try {
      final role = await StorageService.getRole();

      if (!mounted) return;

      // Sesi Admin.
      if (role == 'admin') {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => const AdminHomeScreen(),
          ),
        );
        return;
      }

      // Sesi User DummyJSON.
      if (role == 'user') {
        await AuthService.getCurrentUser();

        if (!mounted) return;

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => const UserHomeScreen(),
          ),
        );
        return;
      }

      // Sesi User lokal hasil Register.
      if (role == 'local_user') {
        final userId = await StorageService.getLocalUserId();

        if (userId == null) {
          throw Exception('Sesi pengguna lokal tidak ditemukan.');
        }

        final user = await UserAccountService.getUserById(userId);

        if (user == null) {
          throw Exception('Akun pengguna tidak ditemukan.');
        }

        if (!mounted) return;

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => const UserHomeScreen(),
          ),
        );
        return;
      }

      // Tidak ada sesi login.
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => const LoginScreen(),
        ),
      );
    } catch (e) {
      await StorageService.removeToken();

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => const LoginScreen(),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFFFFE8EF),
              Color(0xFFFFF8FA),
              Color(0xFFF5EDFA),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFD66B91)
                            .withValues(alpha: 0.15),
                        blurRadius: 25,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.forum_rounded,
                    size: 55,
                    color: Color(0xFFD66B91),
                  ),
                ),
                const SizedBox(height: 25),
                const Text(
                  'Commented',
                  style: TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF49313E),
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Every comment has a story.',
                  style: TextStyle(
                    fontSize: 14,
                    color: Color(0xFF927C89),
                  ),
                ),
                const SizedBox(height: 45),
                const SizedBox(
                  width: 25,
                  height: 25,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: Color(0xFFD66B91),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
