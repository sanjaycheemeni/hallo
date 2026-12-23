import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import 'call_widgets.dart';

/// Shown while ringing or connecting, for both voice and video calls.
class CallingScreen extends StatelessWidget {
  const CallingScreen({
    super.key,
    required this.name,
    required this.voice,
    required this.muted,
    required this.cameraOff,
    required this.speakerOn,
    required this.onMute,
    required this.onCamera,
    required this.onSpeaker,
    required this.onEnd,
    this.avatar = 0,
    this.status = 'Calling… waiting for an answer',
  });

  final String name;
  final int avatar;
  final String status;
  final bool voice;
  final bool muted;
  final bool cameraOff;
  final bool speakerOn;
  final VoidCallback onMute;
  final VoidCallback onCamera;
  final VoidCallback onSpeaker;
  final VoidCallback onEnd;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.hallo.callBackground,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            children: [
              const Spacer(flex: 2),
              CallerHeader(name: name, avatar: avatar, status: status),
              const Spacer(flex: 3),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  CallButton(
                    icon: muted ? Icons.mic_off_outlined : Icons.mic_none_rounded,
                    label: muted ? 'Unmute' : 'Mute',
                    active: muted,
                    onTap: onMute,
                  ),
                  CallButton(
                    icon: Icons.call_end_rounded,
                    label: 'End call',
                    background: context.hallo.endCall,
                    foreground: context.colors.onPrimary,
                    onTap: onEnd,
                  ),
                  if (voice)
                    CallButton(
                      icon: Icons.volume_up_rounded,
                      label: 'Speaker',
                      active: speakerOn,
                      onTap: onSpeaker,
                    )
                  else
                    CallButton(
                      icon: cameraOff
                          ? Icons.videocam_off_outlined
                          : Icons.videocam_outlined,
                      label: cameraOff ? 'Camera on' : 'Camera off',
                      active: cameraOff,
                      onTap: onCamera,
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
            ],
          ),
        ),
      ),
    );
  }
}