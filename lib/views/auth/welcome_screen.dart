import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../theme/app_button_styles.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import 'login_screen.dart';
import 'register_screen.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final hallo = context.hallo;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        body: Stack(
          children: [
            Positioned(
              top: -140,
              right: -120,
              child: _Disc(size: 320, color: hallo.welcomeCorner),
            ),
            Positioned(
              bottom: -400,
              right: -400,
              child: _Disc(size: 620, color: hallo.welcomeCorner),
            ),
            Positioned(
              top: -140,
              right: -120,
              child: _Disc(size: 320, color: hallo.welcomeCorner),
            ),
            Positioned(
              top: 240,
              left: -50,
              child: _Disc(size: 110, color: hallo.welcomeGray),
            ),
            Positioned(
              top: 330,
              right: -40,
              child: _Disc(size: 90, color: hallo.welcomeGray),
            ),
            Positioned(
              bottom: 170,
              left: -90,
              child: _Disc(size: 230, color: hallo.welcomeGray),
            ),
            Positioned(
              bottom: 100,
              right: 50,
              child: _Disc(size: 36, color: hallo.welcomeGray),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg + 4,
                  AppSpacing.xl + 8,
                  AppSpacing.lg + 4,
                  AppSpacing.lg,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Hallo',
                      style: context.text.displaySmall?.copyWith(
                        fontSize: 44,
                        letterSpacing: -1.5,
                        color: hallo.welcomeAccent,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      'Real faces. Real laughs.\nOne tap away.',
                      style: context.text.bodyLarge?.copyWith(
                        color: context.colors.onSurface.withValues(alpha: 0.75),
                        height: 1.45,
                      ),
                    ),
                    Expanded(
                      child: LayoutBuilder(
                        builder: (context, box) {
                          final d = math.min(
                            box.maxHeight,
                            math.min(box.maxWidth, 280.0),
                          );
                          return Center(
                            child: SizedBox(
                              width: d * 0.655,
                              height: d * 0.655,
                              child: Image.asset(
                                'assets/images/emoji.png',
                                fit: BoxFit.contain,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        style: AppButtonStyles.greenPill,
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const RegisterScreen(),
                          ),
                        ),
                        child: const Text('Join Hallo'),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm + 4),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        style: AppButtonStyles.outlinePill,
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const LoginScreen(),
                          ),
                        ),
                        child: const Text('Log in'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Disc extends StatelessWidget {
  const _Disc({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
    );
  }
}
