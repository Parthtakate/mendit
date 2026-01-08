import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';

enum LoginStatus { idle, loading, success, error }

class LoginState {
  final LoginStatus status;
  final String? errorMessage;

  const LoginState({
    this.status = LoginStatus.idle,
    this.errorMessage,
  });

  LoginState copyWith({
    LoginStatus? status,
    String? errorMessage,
  }) {
    return LoginState(
      status: status ?? this.status,
      errorMessage: errorMessage,
    );
  }
}

class LoginNotifier extends StateNotifier<LoginState> {
  LoginNotifier() : super(const LoginState());

  Future<void> login(String email, String password) async {
    state = state.copyWith(status: LoginStatus.loading);

    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      state = state.copyWith(status: LoginStatus.success);
    } on FirebaseAuthException catch (e) {
      state = state.copyWith(
        status: LoginStatus.error,
        errorMessage: e.message ?? 'Login failed',
      );
    }
  }

  void reset() {
    state = const LoginState();
  }
}

final loginProvider =
StateNotifierProvider<LoginNotifier, LoginState>((ref) {
  return LoginNotifier();
});
