import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../controllers/friends_controller.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../widgets/user_avatar.dart';

class BlockedUsersScreen extends ConsumerWidget {
  const BlockedUsersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final blocked = ref.watch(blockedUsersProvider);
    final controller = ref.read(friendsControllerProvider);

    Future<void> unblock(String uid, String name) async {
      final messenger = ScaffoldMessenger.of(context);
      final error = await controller.unblock(uid);
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              error ?? '$name was unblocked. Send a new request to be friends again.',
            ),
          ),
        );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Blocked users')),
      body: blocked.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) {
          debugPrint('Blocked users error: $e');
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Text(
                'Couldn’t load your blocked users. Check your network.',
                textAlign: TextAlign.center,
                style: context.text.bodyMedium,
              ),
            ),
          );
        },
        data: (users) {
          if (users.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Text(
                  'You haven’t blocked anyone.',
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ),
            );
          }
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              for (final u in users)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm + 2),
                  child: Container(
                    padding: const EdgeInsets.all(AppSpacing.sm + 2),
                    decoration: BoxDecoration(
                      color: context.colors.surface,
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                    ),
                    child: Row(
                      children: [
                        UserAvatar(name: u.name, seed: u.uid),
                        const SizedBox(width: AppSpacing.md - 2),
                        Expanded(
                          child: Text(
                            u.name.isEmpty ? 'Unknown' : u.name,
                            overflow: TextOverflow.ellipsis,
                            style: context.text.titleMedium,
                          ),
                        ),
                        TextButton(
                          onPressed: () => unblock(u.uid, u.name),
                          child: const Text('Unblock'),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}