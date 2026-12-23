import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hallo/controllers/call_controller.dart';
import 'package:hallo/models/call_record.dart';
import 'package:hallo/views/home/friend_sheet.dart';

import '../../controllers/auth_controller.dart';
import '../../controllers/friends_controller.dart';
import '../../controllers/presence_controller.dart';
import '../../models/user_profile.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../widgets/user_avatar.dart';
import 'add_friend_sheet.dart';
import 'friend_tile.dart';
import 'online_strip.dart';
import 'request_tile.dart';

class FriendsTab extends ConsumerStatefulWidget {
  const FriendsTab({super.key});

  @override
  ConsumerState<FriendsTab> createState() => _FriendsTabState();
}

class _FriendsTabState extends ConsumerState<FriendsTab> {
  final _search = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _toast(String? message) {
    if (message == null || !mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  // Replaced by the real call in Task 4.
  void _call(UserProfile friend, [CallType type = CallType.video]) => ref
      .read(callControllerProvider.notifier)
      .call(uid: friend.uid, name: friend.name, type: type);
  @override
  Widget build(BuildContext context) {
    final me = ref.watch(profileProvider).value;
    final friendsAsync = ref.watch(friendsProvider);
    final requests = ref.watch(requestsProvider).value ?? const [];
    final onlineIds = ref.watch(onlineUidsProvider);
    final controller = ref.read(friendsControllerProvider);

    final q = _query.trim().toLowerCase();
    final friends = (friendsAsync.value ?? const <UserProfile>[])
        .where((f) => f.name.toLowerCase().contains(q))
        .toList();
    final online = friends.where((f) => onlineIds.contains(f.uid)).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.lg,
        AppSpacing.lg,
      ),
      children: [
        Row(
          children: [
            UserAvatar(
              name: me?.name ?? '',
              seed: me?.uid ?? '',
              avatar: me?.avatar ?? 0,
            ),
            const SizedBox(width: AppSpacing.md - 2),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Good to see you',
                    style: context.text.bodySmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                  Text(me?.name ?? '', style: context.text.titleMedium),
                ],
              ),
            ),
            IconButton.filled(
              tooltip: 'Add a friend',
              onPressed: () => showAddFriendSheet(context),
              style: IconButton.styleFrom(
                backgroundColor: context.hallo.addButton,
                foregroundColor: context.colors.onPrimary,
                fixedSize: const Size(48, 48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.md - 2),
                ),
              ),
              icon: const Icon(Icons.add_rounded),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        TextField(
          controller: _search,
          onChanged: (v) => setState(() => _query = v),
          decoration: const InputDecoration(
            hintText: 'Search friends',
            prefixIcon: Icon(Icons.search_rounded),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        if (requests.isNotEmpty) ...[
          Text('Friend requests', style: context.text.labelLarge),
          const SizedBox(height: AppSpacing.sm + 2),
          for (final r in requests)
            RequestTile(
              request: r,
              onAccept: () async => _toast(await controller.accept(r)),
              onDecline: () async => _toast(await controller.decline(r)),
            ),
          const SizedBox(height: AppSpacing.sm),
        ],
        if (online.isNotEmpty) ...[
          Text('Online now', style: context.text.labelLarge),
          const SizedBox(height: AppSpacing.sm + 2),
          OnlineStrip(friends: online, onTap: _call),
          const SizedBox(height: AppSpacing.md),
        ],
        Text('All friends', style: context.text.labelLarge),
        const SizedBox(height: AppSpacing.sm + 2),
        if (friendsAsync.isLoading && friends.isEmpty)
          const Padding(
            padding: EdgeInsets.all(AppSpacing.lg),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (friendsAsync.hasError && friends.isEmpty)
          const _Note('Couldn’t load your friends. Check your network.')
        else if (friends.isEmpty)
          _Note(
            q.isEmpty
                ? 'No friends yet. Tap + to add one.'
                : 'No friends match your search.',
          )
        else
          for (final f in friends)
            FriendTile(
              friend: f,
              online: onlineIds.contains(f.uid),
              onVoiceCall: () => _call(f, CallType.voice),
              onVideoCall: () => _call(f),
              onOpen: () => showFriendSheet(context, f),
              isVerified: f.isVerified,
            ),
      ],
    );
  }
}

class _Note extends StatelessWidget {
  const _Note(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(AppSpacing.lg),
    child: Text(
      text,
      textAlign: TextAlign.center,
      style: context.text.bodyMedium?.copyWith(
        color: context.colors.onSurfaceVariant,
      ),
    ),
  );
}
