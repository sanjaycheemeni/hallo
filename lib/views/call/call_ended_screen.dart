import 'package:flutter/material.dart';

import '../../models/call_state.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import 'call_widgets.dart';

String endReasonMessage(
  CallEndReason reason,
  String name, {
  bool voice = false,
}) => switch (reason) {
  CallEndReason.declined => '$name declined the call.',
  CallEndReason.busy => '$name is on another call.',
  CallEndReason.noAnswer => 'No answer.',
  CallEndReason.failed => 'Couldn’t connect. Check your network and try again.',
  CallEndReason.connectionLost => 'The connection was lost and the call ended.',
  CallEndReason.ended => 'Call ended.',
  CallEndReason.permissionDenied =>
    voice
        ? 'Microphone access is needed for calls.'
        : 'Camera and microphone access is needed for calls.',
};

class CallEndedScreen extends StatelessWidget {
  const CallEndedScreen({
    super.key,
    required this.name,
    required this.reason,
    required this.onCallAgain,
    required this.onOpenSettings,
    required this.onClose,
    this.avatar = 0,
    this.voice = false,
    this.isVerified = false
  });

  final String name;
  final CallEndReason reason;
  final VoidCallback onCallAgain;
  final VoidCallback onOpenSettings;
  final VoidCallback onClose;
  final int avatar;
  final bool voice;
  final bool isVerified;

  @override
  Widget build(BuildContext context) {
    final denied = reason == CallEndReason.permissionDenied;
    return Scaffold(
      backgroundColor: context.hallo.callBackground,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(flex: 2),
              CallerHeader(
                name: name,
                avatar: avatar,
                status: endReasonMessage(reason, name, voice: voice),
                isVerified: isVerified ,
              ),
              const Spacer(flex: 3),
              FilledButton(
                onPressed: denied ? onOpenSettings : onCallAgain,
                child: Text(denied ? 'Open settings' : 'Call again'),
              ),
              const SizedBox(height: AppSpacing.sm),
              TextButton(onPressed: onClose, child: const Text('Close')),
            ],
          ),
        ),
      ),
    );
  }
}
