import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

/// FirebaseAuth instance provider
final firebaseAuthProvider = Provider<FirebaseAuth>((ref) {
  return FirebaseAuth.instance;
});

/// Firestore instance provider (for consistency & testability)
final firebaseFirestoreProvider = Provider<FirebaseFirestore>((ref) {
  return FirebaseFirestore.instance;
});

/// Auth state stream (logged in / logged out)
final authStateProvider = StreamProvider<User?>((ref) {
  final auth = ref.watch(firebaseAuthProvider);
  return auth.authStateChanges();
});

const defaultRole = 'user';

/// Fetches the user's role from Firestore safely
final userRoleProvider = FutureProvider.family<String, String>((ref, uid) async {
  final firestore = ref.watch(firebaseFirestoreProvider);

  final doc = await firestore.collection('users').doc(uid).get();

  // User document does not exist yet (new user / race condition)
  if (!doc.exists) return defaultRole;

  final data = doc.data();
  if (data == null) return defaultRole;

  final role = data['role'];

  // Defensive: role must be a string
  if (role is! String) return defaultRole;

  // Defensive: allow only known roles
  if (role != 'user' && role != 'provider') return defaultRole;

  return role;
});
