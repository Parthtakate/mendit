import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mendit/features/auth/login_screen.dart';
import 'package:mendit/features/provider/provider_gate.dart';
import 'package:mendit/features/user/screens/user_home_screen.dart';

import 'presentation/providers/auth_provider.dart';

class AuthWrapper extends ConsumerWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);

    return authState.when(
      loading: () => const _LoadingScreen(),
      error: (e, _) => _ErrorScreen(message: e.toString()),
      data: (user) {
        // 🚪 Not logged in
        if (user == null) {
          return const LoginScreen();
        }

        // 🔐 Logged in → resolve role
        final roleAsync = ref.watch(userRoleProvider(user.uid));

        return roleAsync.when(
          loading: () => const _LoadingScreen(),
          error: (e, _) => _ErrorScreen(message: e.toString()),
          data: (role) {

            if (role == 'provider') {
              return const ProviderGate();
            }

            // Default: normal user
            return const UserHomeScreen();
          },
        );
      },
    );
  }
}

/// ─────────────────────────────
/// Reusable UI helpers (NO refactor)
/// ─────────────────────────────

class _LoadingScreen extends StatelessWidget {
  const _LoadingScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: CircularProgressIndicator()),
    );
  }
}

class _ErrorScreen extends StatelessWidget {
  final String message;

  const _ErrorScreen({required this.message});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            message,
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}

class _OnboardingPendingScreen extends StatelessWidget {
  const _OnboardingPendingScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Setting up your account...\nPlease wait.',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
