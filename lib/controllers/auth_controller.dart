import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/user_profile.dart';
import '../services/auth_service.dart';
import '../utils/validators.dart';

final authServiceProvider = Provider<AuthService>(
  (ref) => AuthService(FirebaseAuth.instance, FirebaseFirestore.instance),
);

final authStateProvider = StreamProvider<User?>(
  (ref) => ref.watch(authServiceProvider).authChanges,
);

final profileProvider = StreamProvider<UserProfile?>((ref) {
  final user = ref.watch(authStateProvider).value;
  if (user == null) return const Stream.empty();
  return ref.watch(authServiceProvider).watchProfile(user.uid);
});

class AuthFormState {
  const AuthFormState({this.loading = false, this.error});
  final bool loading;
  final String? error;
}

class AuthController extends Notifier<AuthFormState> {
  @override
  AuthFormState build() => const AuthFormState();

  AuthService get _service => ref.read(authServiceProvider);

  Future<bool> signUp({
    required String name,
    required String email,
    required String password,
    required bool acceptedTerms,
  }) async {
    final err = validateSignUp(
      name: name,
      email: email,
      password: password,
      acceptedTerms: acceptedTerms,
    );
    if (err != null) {
      state = AuthFormState(error: signUpErrorMessage(err));
      return false;
    }
    return _run(
      () => _service.signUp(name: name, email: email, password: password),
    );
  }

  Future<bool> signIn(String email, String password) async {
    if (email.trim().isEmpty || password.isEmpty) {
      state = const AuthFormState(error: 'Enter your email and password.');
      return false;
    }
    return _run(() => _service.signIn(email, password));
  }

  Future<bool> sendReset(String email) async {
    if (email.trim().isEmpty) {
      state = const AuthFormState(error: 'Enter your email first.');
      return false;
    }
    return _run(() => _service.resetPassword(email));
  }

  Future<void> signOut() => _service.signOut();

  void clearError() => state = const AuthFormState();

  Future<bool> _run(Future<void> Function() action) async {
    state = const AuthFormState(loading: true);
    try {
      await action();
      state = const AuthFormState();
      return true;
    } catch (e) {
      state = AuthFormState(error: authErrorMessage(e));
      return false;
    }
  }
}

final authControllerProvider =
    NotifierProvider<AuthController, AuthFormState>(AuthController.new);