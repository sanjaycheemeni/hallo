import 'package:flutter/material.dart';

import '../../models/call_record.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../utils/format.dart';
import '../widgets/user_avatar.dart';

class CallHistoryTile extends StatelessWidget {
  const CallHistoryTile({
    super.key,
    required this.record,
    required this.myUid,
    required this.name,
    required this.onCallBack,
    required this.canCall,
    this.avatar = 0,
  });

  final CallRecord record;
  final String myUid;
  final String name;
  final VoidCallback onCallBack;
  final bool canCall;
  final int avatar;

  @override
  Widget build(BuildContext context) {
    final summary = record.summarize(myUid);
    final duration = record.duration;
    final subtitle = [
      summary.label,
      formatClock(record.createdAt),
      if (record.answeredAt != null && duration != null)
        formatElapsed(duration),
    ].join(' · ');

    final icon = summary.missed
        ? Icons.call_missed_rounded
        : summary.outgoing
        ? Icons.call_made_rounded
        : Icons.call_received_rounded;
    final subtitleColor = summary.missed
        ? context.colors.error
        : context.colors.onSurfaceVariant;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm + 2),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.sm + 2),
        decoration: BoxDecoration(
          color: context.colors.surface,
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
        child: Row(
          children: [
            UserAvatar(
              name: name,
              seed: record.otherUid(myUid),
              avatar: avatar,
            ),
            const SizedBox(width: AppSpacing.md - 2),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.titleMedium?.copyWith(
                      color: summary.missed ? context.colors.error : null,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Icon(icon, size: 15, color: subtitleColor),
                      const SizedBox(width: AppSpacing.xs),
                      Flexible(
                        child: Text(
                          subtitle,
                          overflow: TextOverflow.ellipsis,
                          style: context.text.bodySmall?.copyWith(
                            color: subtitleColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            IconButton.filled(
              tooltip: 'Call back',
              onPressed: onCallBack,
              style: IconButton.styleFrom(
                backgroundColor: context.colors.primary,
                foregroundColor: context.colors.onSurface,
                fixedSize: const Size(44, 44),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.md - 2),
                ),
              ),
              icon: Icon(
                record.type == CallType.voice
                    ? Icons.call_outlined
                    : Icons.videocam_outlined,
                size: 22,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
