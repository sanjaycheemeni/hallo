import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hallo/views/auth/welcome_screen.dart';
import 'package:hallo/views/home/home_shell.dart';

import '../../controllers/auth_controller.dart';

class AuthGate extends ConsumerWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authStateProvider);
    return auth.when(
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (_, t) => const Scaffold(
        body: Center(child: Text('Something went wrong. Restart the app.')),
      ),
      data: (user) => user == null ? const WelcomeScreen() : const HomeShell(),
    );
  }
}
