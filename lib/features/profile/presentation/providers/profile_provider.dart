import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import 'package:mendit/features/auth/presentation/providers/auth_provider.dart';

/// ─────────────────────────
/// Profile State
/// ─────────────────────────
class ProfileState {
  final String name;
  final String email;
  final bool isLoading;

  const ProfileState({
    this.name = '',
    this.email = '',
    this.isLoading = true,
  });

  ProfileState copyWith({
    String? name,
    String? email,
    bool? isLoading,
  }) {
    return ProfileState(
      name: name ?? this.name,
      email: email ?? this.email,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

/// ─────────────────────────
/// Profile Notifier
/// ─────────────────────────
class ProfileNotifier extends StateNotifier<ProfileState> {
  ProfileNotifier(this.ref) : super(const ProfileState()) {
    _init();
  }

  final Ref ref;

  String? _activeUid;
  int _requestToken = 0;



  void _init() {
    // 1️⃣ Handle initial auth state
    final auth = ref.read(authStateProvider);

    auth.whenOrNull(
      data: (user) {
        if (user == null) {
          state = const ProfileState(isLoading: false);
        } else {
          _activeUid = user.uid;
          _loadUser(user);
        }
      },
    );

    // 2️⃣ Listen for auth changes
    ref.listen<AsyncValue<User?>>(
      authStateProvider,
          (previous, next) {
        next.whenOrNull(
          data: (user) {
            if (user == null) {
              _activeUid = null;
              state = const ProfileState(isLoading: false);
              return;
            }

            if (user.uid == _activeUid) {
              return;
            }

            _activeUid = user.uid;
            _loadUser(user);
          },
        );
      },
    );
  }


  Future<void> _loadUser(User user) async {
    final currentToken = ++_requestToken;
    state = state.copyWith(isLoading: true);

    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();

      // Guard against stale async completion
      if (_requestToken != currentToken || _activeUid != user.uid) {
        return;
      }

      final email = user.email ?? '';
      final name = doc.data()?['name'] ??
          (email.contains('@') ? email.split('@')[0] : 'User');

      state = state.copyWith(
        name: name,
        email: email,
        isLoading: false,
      );
    } catch (e, st) {
      debugPrint('Profile load failed: $e');
      debugPrintStack(stackTrace: st);

      if (_requestToken == currentToken) {
        state = state.copyWith(isLoading: false);
      }
    }
  }
}

/// ─────────────────────────
/// Provider (auto-disposed)
/// ─────────────────────────
final profileProvider =
StateNotifierProvider.autoDispose<ProfileNotifier, ProfileState>((ref) {
  return ProfileNotifier(ref);
});
