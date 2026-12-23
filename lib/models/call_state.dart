import '../utils/quality.dart';
import 'call_record.dart';

enum CallPhase {
  idle,
  outgoing,
  incoming,
  connecting,
  active,
  reconnecting,
  ended,
}

enum CallEndReason {
  declined,
  busy,
  noAnswer,
  failed,
  connectionLost,
  ended,
  permissionDenied,
}

class CallState {
  const CallState({
    this.phase = CallPhase.idle,
    this.type = CallType.video,
    this.callId,
    this.peerUid = '',
    this.peerName = '',
    this.muted = false,
    this.cameraOff = false,
    this.speakerOn = true,
    this.frontCamera = true,
    this.remoteReady = false,
    this.elapsed = Duration.zero,
    this.quality = QualityLevel.good,
    this.reconnectLeft = 0,
    this.endReason,
  });

  final CallPhase phase;
  final CallType type;
  final String? callId;
  final String peerUid;
  final String peerName;
  final bool muted;
  final bool cameraOff;
  final bool speakerOn;
  final bool frontCamera;
  final bool remoteReady;
  final Duration elapsed;
  final QualityLevel quality;
  final int reconnectLeft;
  final CallEndReason? endReason;

  bool get isVoice => type == CallType.voice;

  CallState copyWith({
    CallPhase? phase,
    String? callId,
    bool? muted,
    bool? cameraOff,
    bool? speakerOn,
    bool? frontCamera,
    bool? remoteReady,
    Duration? elapsed,
    QualityLevel? quality,
    int? reconnectLeft,
  }) =>
      CallState(
        phase: phase ?? this.phase,
        type: type,
        callId: callId ?? this.callId,
        peerUid: peerUid,
        peerName: peerName,
        muted: muted ?? this.muted,
        cameraOff: cameraOff ?? this.cameraOff,
        speakerOn: speakerOn ?? this.speakerOn,
        frontCamera: frontCamera ?? this.frontCamera,
        remoteReady: remoteReady ?? this.remoteReady,
        elapsed: elapsed ?? this.elapsed,
        quality: quality ?? this.quality,
        reconnectLeft: reconnectLeft ?? this.reconnectLeft,
        endReason: endReason,
      );
}