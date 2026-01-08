import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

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

class ProfileNotifier extends StateNotifier<ProfileState> {
  ProfileNotifier() : super(const ProfileState()) {
    loadUser();
  }

  Future<void> loadUser() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      state = state.copyWith(isLoading: false);
      return;
    }

    try {
      final doc = await FirebaseFirestore.instance
          .collection('users') // ✅ FIXED
          .doc(user.uid)
          .get();

      final email = user.email ?? '';
      final name = doc.data()?['name'] ??
          (email.contains('@') ? email.split('@')[0] : 'User');

      state = state.copyWith(
        name: name,
        email: email,
        isLoading: false,
      );
    } catch (_) {
      state = state.copyWith(isLoading: false);
    }
  }
}

final profileProvider =
StateNotifierProvider<ProfileNotifier, ProfileState>((ref) {
  return ProfileNotifier();
});
