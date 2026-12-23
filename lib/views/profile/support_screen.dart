import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../controllers/support_controller.dart';
import '../../core/app_info.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import 'settings_card.dart';

class SupportScreen extends ConsumerWidget {
  const SupportScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final info = ref.watch(supportInfoProvider).value;
    final support = ref.read(supportControllerProvider);

    void toast(String? message) {
      if (message == null || !context.mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
    }

    Widget chevron() => Icon(
          Icons.chevron_right_rounded,
          color: context.colors.onSurface,
        );

    return Scaffold(
      appBar: AppBar(title: const Text('Support')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          Center(
            child: Container(
              width: 88,
              height: 88,
              padding: const EdgeInsets.all(AppSpacing.md - 2),
              decoration: BoxDecoration(
                color: context.colors.surface,
                borderRadius: BorderRadius.circular(AppRadius.lg + 4),
              ),
              child: Image.asset('assets/images/emoji.png', fit: BoxFit.contain),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            AppInfo.name,
            textAlign: TextAlign.center,
            style: context.text.headlineMedium,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            info?.versionLabel ?? '',
            textAlign: TextAlign.center,
            style: context.text.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            AppInfo.tagline,
            textAlign: TextAlign.center,
            style: context.text.bodyMedium,
          ),
          const SizedBox(height: AppSpacing.xl),
          SettingsCard(
            children: [
              SettingsRow(
                icon: Icons.mail_outline_rounded,
                tint: context.hallo.tileSky,
                label: 'Email us',
                subtitle: AppInfo.supportEmail,
                trailing: chevron(),
                onTap: () async => toast(await support.emailUs()),
              ),
              SettingsRow(
                icon: Icons.chat_bubble_outline_rounded,
                tint: context.hallo.tileMint,
                label: 'Chat on WhatsApp',
                subtitle: AppInfo.supportWhatsAppDisplay,
                trailing: chevron(),
                onTap: () async => toast(await support.openWhatsApp()),
              ),
            ],
          ),
        ],
      ),
    );
  }
}