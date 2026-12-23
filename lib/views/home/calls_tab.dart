import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../controllers/auth_controller.dart';
import '../../controllers/call_controller.dart';
import '../../controllers/call_history_controller.dart';
import '../../controllers/friends_controller.dart';
import '../../controllers/presence_controller.dart';
import '../../models/user_profile.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../utils/format.dart';
import 'call_history_tile.dart';

class CallsTab extends ConsumerWidget {
  const CallsTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(profileProvider).value;
    final history = ref.watch(callHistoryProvider);
    final friends = ref.watch(friendsProvider).value ?? const <UserProfile>[];
    final onlineIds = ref.watch(onlineUidsProvider);
    final names = {for (final f in friends) f.uid: f.name};
    final avatars = {for (final f in friends) f.uid: f.avatar};
    final now = DateTime.now();

    final header = Text('Calls', style: context.text.headlineMedium);

    return history.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Text(
            'Couldn’t load your calls.\n\n$e',
            textAlign: TextAlign.center,
            style: context.text.bodySmall,
          ),
        ),
      ),
      data: (records) {
        final myUid = me?.uid ?? '';
        final children = <Widget>[
          header,
          const SizedBox(height: AppSpacing.md),
        ];

        if (records.isEmpty) {
          children.add(
            Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Text(
                'No calls yet. Your calls will show up here.',
                textAlign: TextAlign.center,
                style: context.text.bodyMedium?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ),
          );
        }

        String? lastLabel;
        for (final r in records) {
          final label = dayLabel(r.createdAt, now);
          if (label != lastLabel) {
            lastLabel = label;
            children.add(
              Padding(
                padding: const EdgeInsets.only(
                  top: AppSpacing.sm,
                  bottom: AppSpacing.sm + 2,
                ),
                child: Text(label, style: context.text.labelLarge),
              ),
            );
          }
          final otherUid = r.otherUid(myUid);
          final name = names[otherUid] ?? r.otherName(myUid);
          final shown = name.isEmpty ? 'Unknown' : name;
          children.add(
            CallHistoryTile(
              avatar: avatars[otherUid] ?? 0,
              record: r,
              myUid: myUid,
              name: shown,
              canCall: onlineIds.contains(otherUid),
              onCallBack: () => ref
                  .read(callControllerProvider.notifier)
                  .call(uid: otherUid, name: shown, type: r.type),
            ),
          );
        }

        return ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.md,
            AppSpacing.lg,
            AppSpacing.lg,
          ),
          children: children,
        );
      },
    );
  }
}
