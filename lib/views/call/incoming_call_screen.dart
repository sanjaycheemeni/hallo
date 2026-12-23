import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import 'call_widgets.dart';

class IncomingCallScreen extends StatelessWidget {
  const IncomingCallScreen({
    super.key,
    required this.name,
    required this.voice,
    required this.onDecline,
    required this.onAccept,
    this.avatar = 0,
  });

  final String name;
  final int avatar;
  final bool voice;
  final VoidCallback onDecline;
  final VoidCallback onAccept;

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
              CallerHeader(
                name: name,
                avatar: avatar,
                status: voice ? 'Incoming voice call' : 'Incoming video call',
              ),
              const Spacer(flex: 3),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  CallButton(
                    icon: Icons.call_end_rounded,
                    label: 'Decline',
                    background: context.hallo.endCall,
                    foreground: context.colors.onPrimary,
                    onTap: onDecline,
                  ),
                  CallButton(
                    icon: voice ? Icons.call_rounded : Icons.videocam_outlined,
                    label: 'Accept',
                    background: context.hallo.acceptCall,
                    foreground: context.colors.onPrimary,
                    onTap: onAccept,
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