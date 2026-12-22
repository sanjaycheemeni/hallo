import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';

import '../models/user_profile.dart';

class AuthService {
  AuthService(this._auth, this._db);

  final FirebaseAuth _auth;
  final FirebaseFirestore _db;

  Stream<User?> get authChanges => _auth.authStateChanges();

  Stream<UserProfile?> watchProfile(String uid) => _db
      .collection('users')
      .doc(uid)
      .snapshots()
      .map(
        (s) => s.data() == null ? null : UserProfile.fromMap(s.id, s.data()!),
      );

  Future<void> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    final cleanEmail = email.trim().toLowerCase();
    final cred = await _auth.createUserWithEmailAndPassword(
      email: cleanEmail,
      password: password,
    );
    final user = cred.user!;
    try {
      await user.updateDisplayName(name.trim());
      final batch = _db.batch();
      batch.set(_db.collection('users').doc(user.uid), {
        'name': name.trim(),
        'email': cleanEmail,
      });
      batch.set(_db.collection('emailIndex').doc(cleanEmail), {
        'uid': user.uid,
      });
      await batch.commit();
    } catch (_) {
      // Don't leave an account behind without a profile.
      await user.delete();
      rethrow;
    }
  }

  Future<void> signIn(String email, String password) =>
      _auth.signInWithEmailAndPassword(email: email.trim(), password: password);

  Future<void> resetPassword(String email) =>
      _auth.sendPasswordResetEmail(email: email.trim());

  Future<void> signOut() async {
    final uid = _auth.currentUser?.uid;
    if (uid != null) {
      try {
        await FirebaseDatabase.instance
            .ref('status/$uid')
            .set({'online': false, 'lastChanged': ServerValue.timestamp})
            .timeout(const Duration(seconds: 3));
      } catch (_) {
        // Still sign out if this fails.
      }
    }
    await _auth.signOut();
  }
}

String authErrorMessage(Object e) {
  if (e is FirebaseAuthException) {
    switch (e.code) {
      case 'email-already-in-use':
        return 'An account with this email already exists.';
      case 'invalid-email':
        return 'Please enter a valid email.';
      case 'weak-password':
        return 'Password needs at least 6 characters.';
      case 'invalid-credential':
      case 'wrong-password':
      case 'user-not-found':
        return 'Email or password is incorrect.';
      case 'too-many-requests':
        return 'Too many attempts. Try again in a few minutes.';
      case 'network-request-failed':
        return 'No connection. Check your network and try again.';
    }
  }
  return 'Something went wrong. Please try again.';
}
