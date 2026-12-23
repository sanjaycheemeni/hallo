import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../controllers/permissions_controller.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import 'settings_card.dart';

class PermissionsScreen extends ConsumerStatefulWidget {
  const PermissionsScreen({super.key});

  @override
  ConsumerState<PermissionsScreen> createState() => _PermissionsScreenState();
}

class _PermissionsScreenState extends ConsumerState<PermissionsScreen> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    // Update the statuses when the person comes back from Android settings.
    _lifecycle = AppLifecycleListener(
      onResume: () =>
          ref.read(permissionsControllerProvider.notifier).refresh(),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(permissionsControllerProvider);
    final c = ref.read(permissionsControllerProvider.notifier);
    final blocked =
        s.camera.isPermanentlyDenied || s.microphone.isPermanentlyDenied;

    return Scaffold(
      appBar: AppBar(title: const Text('Camera and mic')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          Text(
            'Hallo needs both for video calls.',
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          SettingsCard(
            children: [
              _PermissionRow(
                icon: Icons.videocam_outlined,
                tint: context.hallo.tileRose,
                label: 'Camera',
                status: s.camera,
                loaded: s.loaded,
                onAllow: () => c.request(Permission.camera),
                onOpenSettings: c.openSettings,
              ),
              _PermissionRow(
                icon: Icons.mic_none_rounded,
                tint: context.hallo.tileSky,
                label: 'Microphone',
                status: s.microphone,
                loaded: s.loaded,
                onAllow: () => c.request(Permission.microphone),
                onOpenSettings: c.openSettings,
              ),
            ],
          ),
          if (blocked) ...[
            const SizedBox(height: AppSpacing.md),
            Text(
              'Android has stopped asking. Tap Open settings, choose '
              'Permissions, then allow the camera and microphone.',
              style: context.text.bodySmall?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _PermissionRow extends StatelessWidget {
  const _PermissionRow({
    required this.icon,
    required this.tint,
    required this.label,
    required this.status,
    required this.loaded,
    required this.onAllow,
    required this.onOpenSettings,
  });

  final IconData icon;
  final Color tint;
  final String label;
  final PermissionStatus status;
  final bool loaded;
  final VoidCallback onAllow;
  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final granted = status.isGranted;
    final blocked = status.isPermanentlyDenied;

    final subtitle = !loaded
        ? 'Checking…'
        : granted
            ? 'Allowed'
            : blocked
                ? 'Blocked in settings'
                : 'Not allowed';

    Widget? trailing;
    if (loaded) {
      trailing = granted
          ? Icon(Icons.check_circle_rounded, color: context.hallo.online)
          : FilledButton(
              onPressed: blocked ? onOpenSettings : onAllow,
              style: FilledButton.styleFrom(
                minimumSize: const Size(0, 40),
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              ),
              child: Text(blocked ? 'Open settings' : 'Allow'),
            );
    }

    return SettingsRow(
      icon: icon,
      tint: tint,
      label: label,
      subtitle: subtitle,
      trailing: trailing,
    );
  }
}