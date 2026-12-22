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
    final headline = context.text.displaySmall!;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: context.hallo.onboardingBackground,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.xl,
              AppSpacing.lg,
              AppSpacing.lg,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text.rich(
                  TextSpan(
                    style: headline.copyWith(color: context.colors.onPrimary),
                    children: [
                      const TextSpan(text: 'SAY HALLO\n'),
                      TextSpan(
                        text: 'TO CLOSER\nFRIENDS',
                        style: TextStyle(color: context.hallo.onboardingAccent),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                    child: Image.asset(
                      'assets/images/emoji.png',
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
                Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.sm + 2,
                    ),
                    decoration: BoxDecoration(
                      color: context.hallo.onboardingPill,
                      borderRadius: BorderRadius.circular(AppRadius.lg + 8),
                    ),
                    child: Text(
                      'Calls are more fun face to face!',
                      style: context.text.labelLarge?.copyWith(
                        color: context.colors.onSurface,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                FilledButton(
                  style: AppButtonStyles.greenPill,
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const RegisterScreen()),
                  ),
                  child: const Text('Get started'),
                ),
                const SizedBox(height: AppSpacing.sm),
                TextButton(
                  style: TextButton.styleFrom(
                    foregroundColor: context.colors.onPrimary,
                    textStyle: context.text.labelLarge?.copyWith(
                      decoration: TextDecoration.underline,
                    ),
                  ),
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const LoginScreen()),
                  ),
                  child: const Text('I already have an account'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}