import 'package:firebase_auth/firebase_auth.dart';

abstract class AuthRepository {
  Stream<User?> authStateChanges();

  Future<void> login({
    required String email,
    required String password,
  });

  Future<void> signup({
    required String name,
    required String email,
    required String password,
    required String role,
  });

  Future<void> logout();
}
