import 'package:flutter/material.dart';
import 'package:hallo/core/avatars.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../utils/format.dart';
import '../../utils/validators.dart';
import 'call_widgets.dart';

class InCallScreen extends StatelessWidget {
  const InCallScreen({
    super.key,
    required this.name,
    required this.elapsed,
    required this.muted,
    required this.cameraOff,
    required this.onMute,
    required this.onCamera,
    required this.onFlip,
    required this.onEnd,
    this.remoteVideo,
    this.localVideo,
    this.banner,
    this.avatar = 0
  });

  /// Shown above the video, for example "Reconnecting…".
  final Widget? banner;
  final String name;
  final Duration elapsed;
  final bool muted;
  final bool cameraOff;
  final VoidCallback onMute;
  final VoidCallback onCamera;
  final VoidCallback onFlip;
  final VoidCallback onEnd;
  final int avatar;

  /// The friend's video. When null, the design's green placeholder shows.
  final Widget? remoteVideo;

  /// My own video. When null, the dark "You" tile shows.
  final Widget? localVideo;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.hallo.callBackground,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.md,
            AppSpacing.md,
            AppSpacing.md,
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        name,
                        style: context.text.titleMedium,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm + 4,
                        vertical: AppSpacing.xs + 2,
                      ),
                      decoration: BoxDecoration(
                        color: context.hallo.callControl,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        formatElapsed(elapsed),
                        style: context.text.bodyMedium,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.sm + 2),
              if (banner != null) ...[
                banner!,
                const SizedBox(height: AppSpacing.sm),
              ],
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.lg + 8),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      remoteVideo ??
                          ColoredBox(
                            color: context.colors.primary,
                            child: Center(
                              child: isValidAvatar(avatar)
                                  ? CallAvatar(
                                      name: name,
                                      avatar: avatar,
                                      size: 120,
                                    )
                                  : Text(
                                      initialsOf(name),
                                      style: context.text.displaySmall,
                                    ),
                            ),
                          ),
                      Positioned(
                        right: AppSpacing.sm + 4,
                        bottom: AppSpacing.sm + 4,
                        width: 104,
                        height: 144,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(AppRadius.lg),
                          child:
                              localVideo ??
                              ColoredBox(
                                color: context.hallo.selfView,
                                child: Center(
                                  child: Text(
                                    'You',
                                    style: context.text.bodyMedium?.copyWith(
                                      color: context.colors.onPrimary,
                                    ),
                                  ),
                                ),
                              ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  CallButton(
                    icon: muted
                        ? Icons.mic_off_outlined
                        : Icons.mic_none_rounded,
                    label: muted ? 'Unmute' : 'Mute',
                    active: muted,
                    onTap: onMute,
                  ),
                  CallButton(
                    icon: cameraOff
                        ? Icons.videocam_off_outlined
                        : Icons.videocam_outlined,
                    label: cameraOff ? 'Camera on' : 'Camera off',
                    active: cameraOff,
                    onTap: onCamera,
                  ),
                  CallButton(
                    icon: Icons.cached_rounded,
                    label: 'Flip',
                    onTap: onFlip,
                  ),
                  CallButton(
                    icon: Icons.call_end_rounded,
                    label: 'End',
                    background: context.hallo.endCall,
                    foreground: context.colors.onPrimary,
                    onTap: onEnd,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
