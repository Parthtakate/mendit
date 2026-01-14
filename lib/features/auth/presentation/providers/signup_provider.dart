import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

enum SignupStatus { idle, loading, success, error }

class SignupState {
  final SignupStatus status;
  final String? errorMessage;

  const SignupState({
    this.status = SignupStatus.idle,
    this.errorMessage,
  });

  SignupState copyWith({
    SignupStatus? status,
    String? errorMessage,
  }) {
    return SignupState(
      status: status ?? this.status,
      errorMessage: errorMessage,
    );
  }
}

class SignupNotifier extends StateNotifier<SignupState> {
  SignupNotifier() : super(const SignupState());

  Future<void> signup({
    required String name,
    required String email,
    required String password,
  }) async {
    state = state.copyWith(status: SignupStatus.loading);

    UserCredential? credential;

    try {
      // 1️⃣ Create auth user
      credential = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final uid = credential.user!.uid;

      // 2️⃣ Create Firestore user profile (ROLE IS FIXED)
      await FirebaseFirestore.instance.collection('users').doc(uid).set({
        'name': name,
        'email': email,
        'role': 'user', // 🔒 enforced
        'createdAt': FieldValue.serverTimestamp(),
      });

      state = state.copyWith(status: SignupStatus.success);
    } on FirebaseAuthException catch (e) {
      state = state.copyWith(
        status: SignupStatus.error,
        errorMessage: e.message ?? 'Signup failed',
      );
    } catch (_) {
      // 🔥 Rollback auth user ONLY if it was created
      try {
        await credential?.user?.delete();
      } catch (_) {}

      state = state.copyWith(
        status: SignupStatus.error,
        errorMessage: 'Account creation failed. Please try again.',
      );
    }
  }

  void reset() {
    state = const SignupState();
  }
}

final signupProvider =
StateNotifierProvider<SignupNotifier, SignupState>((ref) {
  return SignupNotifier();
});
