import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hallo/models/call_record.dart';

import '../../controllers/call_controller.dart';
import '../../controllers/friends_controller.dart';
import '../../controllers/presence_controller.dart';
import '../../models/user_profile.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../profile/settings_card.dart';
import '../widgets/user_avatar.dart';

Future<void> showFriendSheet(BuildContext context, UserProfile friend) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: Theme.of(context).scaffoldBackgroundColor,
    builder: (_) => FriendSheet(friend: friend),
  );
}

class FriendSheet extends ConsumerWidget {
  const FriendSheet({super.key, required this.friend});

  final UserProfile friend;

  Future<bool> _confirm(
    BuildContext context, {
    required String title,
    required String message,
    required String action,
  }) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: ctx.colors.error,
              foregroundColor: ctx.colors.onError,
              minimumSize: const Size(0, 44),
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(action),
          ),
        ],
      ),
    );
    return ok == true;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final live =
        ref
            .watch(friendsProvider)
            .value
            ?.where((f) => f.uid == friend.uid)
            .firstOrNull ??
        friend;
    final online = ref.watch(onlineUidsProvider).contains(live.uid);
    final controller = ref.read(friendsControllerProvider);

    Future<void> run({
      required Future<String?> Function() action,
      required String success,
    }) async {
      final messenger = ScaffoldMessenger.of(context);
      final nav = Navigator.of(context);
      final error = await action();
      if (error != null) {
        messenger
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(error)));
        return;
      }
      nav.pop();
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(success)));
    }

    Future<void> unfriend() async {
      final ok = await _confirm(
        context,
        title: 'Unfriend ${live.name}?',
        message:
            'You will no longer see each other in your lists. '
            'You can add each other again later.',
        action: 'Unfriend',
      );
      if (!ok || !context.mounted) return;
      await run(
        action: () => controller.unfriend(live.uid),
        success: '${live.name} was removed from your friends.',
      );
    }

    Future<void> block() async {
      final ok = await _confirm(
        context,
        title: 'Block ${live.name}?',
        message:
            'They won’t be able to call you or send you requests, and '
            'you will be unfriended. You can unblock them later from your '
            'profile.',
        action: 'Block',
      );
      if (!ok || !context.mounted) return;
      await run(
        action: () => controller.block(live.uid, live.name),
        success: '${live.name} was blocked.',
      );
    }

    void startCall(CallType type) {
      Navigator.of(context).pop();
      ref
          .read(callControllerProvider.notifier)
          .call(uid: live.uid, name: live.name, type: type);
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        0,
        AppSpacing.lg,
        AppSpacing.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: OnlineAvatar(
              name: live.name,
              seed: live.uid,
              avatar: live.avatar,
              online: online,
              size: 96,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            live.name,
            textAlign: TextAlign.center,
            style: context.text.titleLarge,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            live.email,
            textAlign: TextAlign.center,
            style: context.text.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: online ? context.hallo.online : context.hallo.offline,
                ),
              ),
              const SizedBox(width: AppSpacing.sm - 2),
              Text(
                online ? 'Online' : 'Offline',
                style: context.text.bodySmall,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: online ? () => startCall(CallType.voice) : null,
                  icon: const Icon(Icons.call_outlined),
                  label: const Text('Voice call'),
                ),
              ),
              const SizedBox(width: AppSpacing.sm + 4),
              Expanded(
                child: FilledButton.icon(
                  onPressed: online ? () => startCall(CallType.video) : null,
                  icon: const Icon(Icons.videocam_outlined),
                  label: const Text('Video call'),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          SettingsCard(
            children: [
              SettingsRow(
                icon: Icons.person_remove_outlined,
                tint: context.hallo.tileSand,
                label: 'Unfriend',
                onTap: unfriend,
              ),
              SettingsRow(
                icon: Icons.block_rounded,
                tint: context.hallo.tileRose,
                label: 'Block',
                onTap: block,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
