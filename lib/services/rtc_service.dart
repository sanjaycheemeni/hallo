import 'dart:async';

import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:permission_handler/permission_handler.dart';

import '../core/ice_config.dart';
import '../utils/quality.dart';

enum RtcLinkState { connecting, connected, disconnected, failed }

double _n(dynamic v) {
  if (v is num) return v.toDouble();
  if (v is String) return double.tryParse(v) ?? 0;
  return 0;
}

class RtcService {
  final localRenderer = RTCVideoRenderer();
  final remoteRenderer = RTCVideoRenderer();

  void Function(RtcLinkState state)? onLink;
  void Function(RTCIceCandidate candidate)? onLocalCandidate;
  void Function()? onRemoteVideo;
  void Function(StatsSample sample)? onStats;

  RTCPeerConnection? _pc;
  MediaStream? _local;
  Timer? _statsTimer;
  final _pending = <RTCIceCandidate>[];

  bool _remoteSet = false;
  bool _closed = false;
  bool _cameraOn = true;
  bool _suspended = false;
  double _prevLost = 0;
  double _prevReceived = 0;

  static Future<bool> ensurePermissions({bool video = true}) async {
    final wanted = [Permission.microphone, if (video) Permission.camera];
    final r = await wanted.request();
    return wanted.every((p) => r[p]?.isGranted == true);
  }

  Future<void> start({bool video = true}) async {
    await localRenderer.initialize();
    await remoteRenderer.initialize();
    if (_closed) return;

    final stream = await navigator.mediaDevices.getUserMedia({
      'audio': {
        'echoCancellation': true,
        'noiseSuppression': true,
        'autoGainControl': true,
      },
      'video': video
          ? {
              'facingMode': 'user',
              'width': {'ideal': 1280},
              'height': {'ideal': 720},
              'frameRate': {'ideal': 30},
            }
          : false,
    });
    if (_closed) {
      await stream.dispose();
      return;
    }
    _local = stream;
    localRenderer.srcObject = stream;

    final pc = await createPeerConnection(iceConfig);
    if (_closed) {
      await pc.close();
      return;
    }
    _pc = pc;

    for (final track in stream.getTracks()) {
      await pc.addTrack(track, stream);
    }

    pc.onTrack = (event) {
      if (event.streams.isEmpty) return;
      remoteRenderer.srcObject = event.streams.first;
      if (event.track.kind == 'video') onRemoteVideo?.call();
    };
    pc.onIceCandidate = (c) => onLocalCandidate?.call(c);
    pc.onIceConnectionState = (s) {
      switch (s) {
        case RTCIceConnectionState.RTCIceConnectionStateConnected:
        case RTCIceConnectionState.RTCIceConnectionStateCompleted:
          onLink?.call(RtcLinkState.connected);
        case RTCIceConnectionState.RTCIceConnectionStateDisconnected:
          onLink?.call(RtcLinkState.disconnected);
        case RTCIceConnectionState.RTCIceConnectionStateFailed:
          onLink?.call(RtcLinkState.failed);
        case RTCIceConnectionState.RTCIceConnectionStateNew:
        case RTCIceConnectionState.RTCIceConnectionStateChecking:
          onLink?.call(RtcLinkState.connecting);
        case RTCIceConnectionState.RTCIceConnectionStateClosed:
        case RTCIceConnectionState.RTCIceConnectionStateCount:
          break;
      }
    };

    _statsTimer = Timer.periodic(const Duration(seconds: 1), (_) => _poll());
    await setSpeaker(
      video,
    ); // video calls start on the speaker, voice on the earpiece
  }

  Future<void> setSpeaker(bool on) async {
    try {
      await Helper.setSpeakerphoneOn(on);
    } catch (_) {}
  }

  Future<RTCSessionDescription> createOffer() async {
    final pc = _pc!;
    final offer = await pc.createOffer();
    await pc.setLocalDescription(offer);
    return offer;
  }

  Future<RTCSessionDescription> createRestartOffer() async {
    await _pc!.restartIce();
    return createOffer();
  }

  Future<RTCSessionDescription> createAnswer() async {
    final pc = _pc!;
    final answer = await pc.createAnswer();
    await pc.setLocalDescription(answer);
    return answer;
  }

  Future<void> setRemote(RTCSessionDescription d) async {
    final pc = _pc!;
    await pc.setRemoteDescription(d);
    _remoteSet = true;
    final queued = List.of(_pending);
    _pending.clear();
    for (final c in queued) {
      try {
        await pc.addCandidate(c);
      } catch (_) {}
    }
  }

  Future<void> addRemoteCandidate(RTCIceCandidate c) async {
    if (!_remoteSet || _pc == null) {
      _pending.add(c);
      return;
    }
    try {
      await _pc!.addCandidate(c);
    } catch (_) {
      // Candidates from an older connection attempt can be refused safely.
    }
  }

  void setMuted(bool muted) {
    for (final t in _local?.getAudioTracks() ?? <MediaStreamTrack>[]) {
      t.enabled = !muted;
    }
  }

  void setCameraOn(bool on) {
    _cameraOn = on;
    _applyVideoEnabled();
  }

  void _applyVideoEnabled() {
    for (final t in _local?.getVideoTracks() ?? <MediaStreamTrack>[]) {
      t.enabled = _cameraOn && !_suspended;
    }
  }

  Future<void> flip() async {
    final tracks = _local?.getVideoTracks() ?? [];
    if (tracks.isNotEmpty) await Helper.switchCamera(tracks.first);
  }

  /// Weak: smaller picture. Very weak: video paused, audio continues.
  Future<void> applyQuality(QualityLevel level) async {
    _suspended = level == QualityLevel.veryWeak;
    _applyVideoEnabled();
    final low = level != QualityLevel.good;
    try {
      final senders = await _pc?.getSenders() ?? [];
      for (final sender in senders) {
        if (sender.track?.kind != 'video') continue;
        final params = sender.parameters;
        final encodings = params.encodings;
        if (encodings == null || encodings.isEmpty) continue;
        for (final e in encodings) {
          e.scaleResolutionDownBy = low ? 2.0 : 1.0;
          e.maxBitrate = low ? 350000 : 2500000;
        }
        await sender.setParameters(params);
      }
    } catch (_) {}
  }

  Future<void> _poll() async {
    final pc = _pc;
    if (pc == null || _closed) return;
    try {
      final reports = await pc.getStats();
      var lost = 0.0;
      var received = 0.0;
      var rtt = 0.0;
      for (final r in reports) {
        final v = r.values;
        if (r.type == 'inbound-rtp') {
          lost += _n(v['packetsLost']);
          received += _n(v['packetsReceived']);
        } else if (r.type == 'candidate-pair' &&
            (v['nominated'] == true || v['state'] == 'succeeded')) {
          final t = _n(v['currentRoundTripTime']);
          if (t > 0) rtt = t * 1000;
        }
      }
      final dLost = (lost - _prevLost).clamp(0, double.infinity).toDouble();
      final dReceived = (received - _prevReceived)
          .clamp(0, double.infinity)
          .toDouble();
      _prevLost = lost;
      _prevReceived = received;
      final total = dLost + dReceived;
      onStats?.call(
        StatsSample(
          lossPercent: total > 0 ? dLost / total * 100 : 0,
          rttMs: rtt,
        ),
      );
    } catch (_) {}
  }

  Future<void> close() async {
    if (_closed) return;
    _closed = true;
    onLink = null;
    onLocalCandidate = null;
    onRemoteVideo = null;
    onStats = null;
    _statsTimer?.cancel();
    for (final t in _local?.getTracks() ?? <MediaStreamTrack>[]) {
      try {
        await t.stop();
      } catch (_) {}
    }
    await _local?.dispose();
    await _pc?.close();
    localRenderer.srcObject = null;
    remoteRenderer.srcObject = null;
    await localRenderer.dispose();
    await remoteRenderer.dispose();
  }
}
