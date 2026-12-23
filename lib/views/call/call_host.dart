import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';

import '../../controllers/call_controller.dart';
import '../../controllers/friends_controller.dart';
import '../../controllers/profile_controller.dart';
import '../../models/call_state.dart';
import '../../utils/quality.dart';
import 'call_ended_screen.dart';
import 'call_widgets.dart';
import 'calling_screen.dart';
import 'in_call_screen.dart';
import 'incoming_call_screen.dart';
import 'voice_call_screen.dart';

class CallHost extends ConsumerWidget {
  const CallHost({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final phase = ref.watch(callControllerProvider.select((s) => s.phase));
    return Stack(
      children: [
        child,
        if (phase != CallPhase.idle) const Positioned.fill(child: _CallRoot()),
      ],
    );
  }
}

class _CallRoot extends ConsumerWidget {
  const _CallRoot();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(callControllerProvider);
    final c = ref.read(callControllerProvider.notifier);
    final rtc = c.rtc;
    final avatar = ref.watch(friendAvatarProvider(s.peerUid));

    switch (s.phase) {
      case CallPhase.idle:
        return const SizedBox.shrink();

      case CallPhase.outgoing:
      case CallPhase.connecting:
        return CallingScreen(
          name: s.peerName,
          avatar: avatar,
          voice: s.isVoice,
          status: s.phase == CallPhase.outgoing
              ? 'Calling… waiting for an answer'
              : 'Connecting…',
          muted: s.muted,
          cameraOff: s.cameraOff,
          speakerOn: s.speakerOn,
          onMute: c.toggleMute,
          onCamera: c.toggleCamera,
          onSpeaker: c.toggleSpeaker,
          onEnd: c.hangUp,
        );

      case CallPhase.incoming:
        return IncomingCallScreen(
          name: s.peerName,
          avatar: avatar,
          voice: s.isVoice,
          onDecline: c.hangUp,
          onAccept: c.accept,
        );

      case CallPhase.active:
      case CallPhase.reconnecting:
        if (s.isVoice) {
          return VoiceCallScreen(
            name: s.peerName,
            avatar: avatar,
            elapsed: s.elapsed,
            muted: s.muted,
            speakerOn: s.speakerOn,
            onMute: c.toggleMute,
            onSpeaker: c.toggleSpeaker,
            onEnd: c.hangUp,
            banner: _banner(s, c),
          );
        }
        return InCallScreen(
          name: s.peerName,
          avatar: avatar,
          elapsed: s.elapsed,
          muted: s.muted,
          cameraOff: s.cameraOff,
          onMute: c.toggleMute,
          onCamera: c.toggleCamera,
          onFlip: c.flipCamera,
          onEnd: c.hangUp,
          banner: _banner(s, c),
          remoteVideo: (rtc != null && s.remoteReady)
              ? RTCVideoView(
                  rtc.remoteRenderer,
                  objectFit: RTCVideoViewObjectFit.RTCVideoViewObjectFitCover,
                )
              : null,
          localVideo: (rtc != null && !s.cameraOff)
              ? RTCVideoView(
                  rtc.localRenderer,
                  mirror: s.frontCamera,
                  objectFit: RTCVideoViewObjectFit.RTCVideoViewObjectFitCover,
                )
              : null,
        );

      case CallPhase.ended:
        return CallEndedScreen(
          name: s.peerName,
          avatar: avatar,
          voice: s.isVoice,
          reason: s.endReason ?? CallEndReason.ended,
          onCallAgain: c.callAgain,
          onOpenSettings:
              ref.read(profileControllerProvider).openPermissionSettings,
          onClose: c.dismiss,
          isVerified:true ,
        );
    }
  }

  Widget? _banner(CallState s, CallController c) {
    if (s.phase == CallPhase.reconnecting) {
      return CallBanner(
        message: 'Reconnecting… call ends in ${s.reconnectLeft}s',
        actionLabel: 'End now',
        onAction: c.hangUp,
      );
    }
    switch (s.quality) {
      case QualityLevel.veryWeak:
        return CallBanner(
          message: s.isVoice
              ? 'Very weak connection. The call may cut out.'
              : 'Very weak connection. Video is paused to keep the audio going.',
        );
      case QualityLevel.weak:
        return CallBanner(
          message: s.isVoice
              ? 'Weak connection. The audio may break up.'
              : 'Weak connection. Lowering the video quality.',
        );
      case QualityLevel.good:
        return null;
    }
  }
}