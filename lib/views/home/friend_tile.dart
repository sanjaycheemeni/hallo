import 'package:flutter/material.dart';

import '../../models/user_profile.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../widgets/user_avatar.dart';

class FriendTile extends StatelessWidget {
  const FriendTile({
    super.key,
    required this.friend,
    required this.online,
    required this.onVoiceCall,
    required this.onVideoCall,
    required this.onOpen,
    required this.isVerified,
  });

  final UserProfile friend;
  final bool online;
  final VoidCallback onVoiceCall;
  final VoidCallback onVideoCall;
  final VoidCallback onOpen;
  final bool isVerified;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppRadius.lg);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm + 2),
      child: Material(
        color: context.colors.surface,
        borderRadius: radius,
        child: InkWell(
          borderRadius: radius,
          onTap: onOpen,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.sm + 2),
            child: Row(
              children: [
                OnlineAvatar(
                  name: friend.name,
                  seed: friend.uid,
                  avatar: friend.avatar,
                  online: online,
                ),
                const SizedBox(width: AppSpacing.md - 2),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: .center,
                        children: [
                          Text(
                            friend.name,
                            overflow: TextOverflow.ellipsis,
                            style: context.text.titleMedium,
                          ),
                          if (isVerified)
                            Icon(Icons.verified, size: 15, color: Colors.blue),
                        ],
                      ),
                      Text(
                        online ? 'Online' : 'Offline',
                        style: context.text.bodySmall?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                _CallIcon(
                  icon: Icons.call_outlined,
                  tooltip: 'Voice call',
                  enabled: online,
                  filled: false,
                  onTap: onVoiceCall,
                ),
                const SizedBox(width: AppSpacing.sm),
                _CallIcon(
                  icon: Icons.videocam_outlined,
                  tooltip: 'Video call',
                  enabled: online,
                  filled: true,
                  onTap: onVideoCall,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CallIcon extends StatelessWidget {
  const _CallIcon({
    required this.icon,
    required this.tooltip,
    required this.enabled,
    required this.filled,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final bool enabled;
  final bool filled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return IconButton.filled(
      tooltip: tooltip,
      onPressed: enabled ? onTap : null,
      style: IconButton.styleFrom(
        backgroundColor: filled
            ? context.colors.primary
            : context.hallo.callControl,
        foregroundColor: context.colors.onSurface,
        disabledBackgroundColor: context.hallo.friendCallOff,
        disabledForegroundColor: context.colors.onSurfaceVariant,
        fixedSize: const Size(44, 44),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md - 2),
        ),
      ),
      icon: Icon(icon, size: 22),
    );
  }
}
