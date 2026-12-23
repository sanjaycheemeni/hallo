import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'services/call_device_service.dart';
import 'theme/app_theme.dart';
import 'views/auth/auth_gate.dart';
import 'views/call/call_host.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  CallDeviceService.init();
  runApp(const ProviderScope(child: HalloApp()));
}

class HalloApp extends StatelessWidget {
  const HalloApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Hallo',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      builder: (context, child) =>
          CallHost(child: child ?? const SizedBox.shrink()),
      home: const AuthGate(),
    );
  }
}