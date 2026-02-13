import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../domain/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  AuthRepositoryImpl(this._auth, this._firestore);

  @override
  Stream<User?> authStateChanges() {
    return _auth.authStateChanges();
  }

  @override
  Future<void> login({
    required String email,
    required String password,
  }) async {
    await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  @override
  Future<void> signup({
    required String name,
    required String email,
    required String password,
    required String role,
  }) async {
    print('🔥 SIGNUP METHOD CALLED');
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    final uid = credential.user!.uid;

    print('📨 Creating Firestore user');
    print('ROLE = $role | NAME = $name | EMAIL = $email');

    try {
      await _firestore.collection('users').doc(uid).set({
        'name': name,
        'email': email,
        'role': role,
        'createdAt': FieldValue.serverTimestamp(),
      });

      print('✅ USER DOCUMENT CREATED');
    } catch (e) {
      print('❌ FIRESTORE ERROR: $e');
    }

  }

  @override
  Future<void> logout() async {
    await _auth.signOut();
  }
}
