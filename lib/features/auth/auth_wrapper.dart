import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mendit/features/auth/login_screen.dart';
import 'package:mendit/features/auth/signup_screen.dart';
import 'package:mendit/features/provider/screens/provider_gate.dart';
import 'package:mendit/features/user/screens/user_home_screen.dart';

import 'presentation/providers/auth_provider.dart';

class AuthWrapper extends ConsumerWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);

    return authState.when(
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => Scaffold(
        body: Center(child: Text(e.toString())),
      ),
      data: (user) {
        // ❌ Not logged in
        if (user == null) {
          return const LoginScreen();
        }

        // ✅ Logged in → check role
        final roleAsync = ref.watch(userRoleProvider(user.uid));

        return roleAsync.when(
          loading: () => const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          ),
          error: (e, _) => Scaffold(
            body: Center(child: Text(e.toString())),
          ),
          data: (role) {
            if (role == null) {
              return const SignupScreen();
            }

            if (role == 'provider') {
              return const ProviderGate();
            }

            return const UserHomeScreen();
          },
        );
      },
    );
  }
}
