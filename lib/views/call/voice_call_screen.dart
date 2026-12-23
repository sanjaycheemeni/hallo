import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../utils/format.dart';
import 'call_widgets.dart';

class VoiceCallScreen extends StatelessWidget {
  const VoiceCallScreen({
    super.key,
    required this.name,
    required this.elapsed,
    required this.muted,
    required this.speakerOn,
    required this.onMute,
    required this.onSpeaker,
    required this.onEnd,
    this.avatar = 0,
    this.banner,
  });

  final String name;
  final int avatar;
  final Duration elapsed;
  final bool muted;
  final bool speakerOn;
  final VoidCallback onMute;
  final VoidCallback onSpeaker;
  final VoidCallback onEnd;
  final Widget? banner;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.hallo.callBackground,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            children: [
              if (banner != null) banner!,
              const Spacer(flex: 2),
              CallerHeader(
                name: name,
                avatar: avatar,
                status: formatElapsed(elapsed),
              ),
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
                    icon: Icons.volume_up_rounded,
                    label: 'Speaker',
                    active: speakerOn,
                    onTap: onSpeaker,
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
              const SizedBox(height: AppSpacing.md),
            ],
          ),
        ),
      ),
    );
  }
}