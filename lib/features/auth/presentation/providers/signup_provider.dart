import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/auth_repository.dart';
import '../providers/auth_repository_provider.dart';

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
  final AuthRepository _authRepository;

  SignupNotifier(this._authRepository) : super(const SignupState());

  Future<void> signup({
    required String name,
    required String email,
    required String password,
  }) async {
    state = state.copyWith(status: SignupStatus.loading);

    try {
      await _authRepository.signup(
        name: name,
        email: email,
        password: password,
        role: 'user', // 🔒 enforced default
      );

      state = state.copyWith(status: SignupStatus.success);
    } catch (e, stack) {
      print('❌ SIGNUP ERROR: $e');
      print(stack);

      state = state.copyWith(
        status: SignupStatus.error,
        errorMessage: e.toString(),
      );
    }
  }

  void reset() {
    state = const SignupState();
  }
}

final signupProvider =
StateNotifierProvider<SignupNotifier, SignupState>((ref) {
  final authRepo = ref.read(authRepositoryProvider);
  return SignupNotifier(authRepo);
});
