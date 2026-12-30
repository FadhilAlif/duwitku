import 'package:duwitku/core/providers/auth_provider.dart';
import 'package:duwitku/core/providers/profile_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Layar transisi autentikasi tanpa delay artifisial 2 detik (`ADR-05`).
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _redirect());
  }

  Future<void> _redirect() async {
    if (!mounted) return;

    final session = ref.read(authRepositoryProvider).currentSession;
    if (session == null) {
      context.go('/login');
      return;
    }

    try {
      final phoneNumber = await ref
          .read(profileRepositoryProvider)
          .getPhoneNumber(session.user.id);

      if (!mounted) return;
      if (phoneNumber == null || phoneNumber.isEmpty) {
        context.go('/input_phone');
      } else {
        context.go('/home');
      }
    } catch (_) {
      // Fallback ke beranda agar error jaringan sementara tidak mengunci user.
      if (mounted) context.go('/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              'assets/duwitku_logo_cropped.png',
              width: 200,
              height: 200,
              fit: BoxFit.contain,
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                strokeWidth: 3,
                color: colorScheme.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
