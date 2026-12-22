import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../controllers/auth_controller.dart';
import '../../controllers/profile_controller.dart';
import '../../theme/app_button_styles.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import 'edit_name_sheet.dart';
import 'profile_header.dart';
import 'settings_card.dart';

class ProfileTab extends ConsumerWidget {
  const ProfileTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider).value;
    if (profile == null) {
      return const Center(child: CircularProgressIndicator());
    }
    final controller = ref.read(profileControllerProvider);

    void toast(String? message) {
      if (message == null || !context.mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
    }

    void edit() => showEditNameSheet(context, profile.name);

    Widget chevron() => Icon(
          Icons.chevron_right_rounded,
          color: context.colors.onSurface,
        );

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.lg,
        AppSpacing.lg,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ProfileHeader(name: profile.name, uid: profile.uid, onEdit: edit),
          Text(
            profile.name,
            textAlign: TextAlign.center,
            style: context.text.titleLarge,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            profile.email,
            textAlign: TextAlign.center,
            style: context.text.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          SettingsCard(
            children: [
              SettingsRow(
                icon: Icons.person_outline_rounded,
                tint: context.hallo.tileLilac,
                label: 'Edit profile',
                trailing: chevron(),
                onTap: edit,
              ),
              SettingsRow(
                icon: Icons.check_rounded,
                tint: context.hallo.tileMint,
                label: 'Online status',
                trailing: Switch(
                  value: profile.showOnline,
                  onChanged: (v) async =>
                      toast(await controller.setShowOnline(v)),
                ),
                onTap: () async =>
                    toast(await controller.setShowOnline(!profile.showOnline)),
              ),
              SettingsRow(
                icon: Icons.notifications_none_rounded,
                tint: context.hallo.tileSky,
                label: 'Notifications',
                trailing: Switch(
                  value: profile.notificationsOn,
                  onChanged: (v) async =>
                      toast(await controller.setNotifications(v)),
                ),
                onTap: () async => toast(
                  await controller.setNotifications(!profile.notificationsOn),
                ),
              ),
              SettingsRow(
                icon: Icons.videocam_outlined,
                tint: context.hallo.tileRose,
                label: 'Camera and mic',
                trailing: chevron(),
                onTap: controller.openPermissionSettings,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          FilledButton(
            style: AppButtonStyles.dangerSoft,
            onPressed: () => ref.read(authControllerProvider.notifier).signOut(),
            child: const Text('Log out'),
          ),
        ],
      ),
    );
  }
}