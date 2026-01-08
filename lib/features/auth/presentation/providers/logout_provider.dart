import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/auth_repository.dart';
import 'auth_repository_provider.dart';

enum LogoutStatus { idle, loading, success, error }

class LogoutState {
  final LogoutStatus status;
  final String? errorMessage;

  const LogoutState({
    this.status = LogoutStatus.idle,
    this.errorMessage,
  });

  LogoutState copyWith({
    LogoutStatus? status,
    String? errorMessage,
  }) {
    return LogoutState(
      status: status ?? this.status,
      errorMessage: errorMessage,
    );
  }
}

class LogoutNotifier extends StateNotifier<LogoutState> {
  LogoutNotifier(this._repo) : super(const LogoutState());

  final AuthRepository _repo;

  Future<void> logout() async {
    state = state.copyWith(status: LogoutStatus.loading);
    try {
      await _repo.logout();
      state = state.copyWith(status: LogoutStatus.success);
    } catch (e) {
      state = state.copyWith(
        status: LogoutStatus.error,
        errorMessage: e.toString(),
      );
    }
  }

  void reset() {
    state = const LogoutState();
  }
}

final logoutProvider =
StateNotifierProvider<LogoutNotifier, LogoutState>((ref) {
  return LogoutNotifier(ref.read(authRepositoryProvider));
});
