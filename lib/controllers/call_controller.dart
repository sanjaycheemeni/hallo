import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';

import '../core/call_config.dart';
import '../models/call_record.dart';
import '../models/call_state.dart';
import '../services/call_device_service.dart';
import '../services/rtc_service.dart';
import '../services/signaling_service.dart';
import '../utils/quality.dart';
import 'auth_controller.dart';

final signalingServiceProvider = Provider<SignalingService>(
  (ref) => SignalingService(FirebaseFirestore.instance),
);

class CallController extends Notifier<CallState> {
  SignalingService get _signaling => ref.read(signalingServiceProvider);

  RtcService? _rtc;
  RtcService? get rtc => _rtc;

  StreamSubscription<List<IncomingCall>>? _incomingSub;
  StreamSubscription<CallSignal>? _callSub;
  StreamSubscription<RTCIceCandidate>? _candidateSub;
  Timer? _ringTimer;
  Timer? _connectTimer;
  Timer? _graceTimer;
  Timer? _reconnectTimer;
  Timer? _tickTimer;

  final _samples = <StatsSample>[];
  final _clock = Stopwatch();

  String _myUid = '';
  String? _callId;
  CallSignal? _lastSignal;
  int _token = 0;
  bool _isCaller = false;
  bool _accepted = false;
  bool _negotiating = false;
  int _offerN = 0;
  int _appliedAnswer = 0;
  int _handledOffer = 0;
  int _reconnectLeft = 0;

  @override
  CallState build() {
    final uid = ref.watch(authStateProvider.select((a) => a.value?.uid));
    ref.onDispose(() {
      _incomingSub?.cancel();
      _incomingSub = null;
      final id = _callId;
      if (id != null) {
        unawaited(
          _signaling.finish(id, CallStatus.ended).catchError((_) {}),
        );
      }
      _teardown();
    });
    _myUid = uid ?? '';
    _resetFlags();
    if (uid != null) {
      _incomingSub =
          _signaling.watchIncoming(uid).listen(_onIncoming, onError: (_) {});
    }
    return const CallState();
  }

  bool get _isFree =>
      state.phase == CallPhase.idle || state.phase == CallPhase.ended;

  // ---------------------------------------------------------------- calling

  Future<void> call({
    required String uid,
    required String name,
    CallType type = CallType.video,
  }) async {
    if (!_isFree || _myUid.isEmpty) return;
    final myName = ref.read(profileProvider).value?.name ?? '';
    final video = type == CallType.video;

    _teardown();
    _resetFlags();
    final token = _token;
    _isCaller = true;
    state = CallState(
      phase: CallPhase.outgoing,
      type: type,
      peerUid: uid,
      peerName: name,
      speakerOn: video,
    );

    try {
      if (!await RtcService.ensurePermissions(video: video)) {
        if (token == _token) _finish(CallEndReason.permissionDenied);
        return;
      }
      final callId = await _signaling.createCall(
        callerId: _myUid,
        callerName: myName,
        calleeId: uid,
        calleeName: name,
        type: type,
      );
      if (token != _token) {
        unawaited(_signaling.cancel(callId).catchError((_) => false));
        return;
      }
      _callId = callId;
      state = state.copyWith(callId: callId);
      _callSub = _signaling
          .watchCall(callId)
          .listen(_onCallDoc, onError: (_) => _fail(CallEndReason.failed));

      await _startMedia(callId);
      if (token != _token) return;

      final offer = await _rtc!.createOffer();
      _offerN = 1;
      await _signaling.setOffer(callId, offer, _offerN);
      if (token != _token) return;
      _ringTimer = Timer(CallConfig.ringTimeout, () => _onRingTimeout(callId));
    } catch (_) {
      if (token == _token) _fail(CallEndReason.failed);
    }
  }

  Future<void> callAgain() async {
    final uid = state.peerUid;
    final name = state.peerName;
    final type = state.type;
    if (state.phase != CallPhase.ended || uid.isEmpty) return;
    state = const CallState();
    await call(uid: uid, name: name, type: type);
  }

  // --------------------------------------------------------------- incoming

  void _onIncoming(List<IncomingCall> calls) {
    final fresh = calls
        .where((c) => c.isFresh && c.id != state.callId)
        .toList()
      ..sort(
        (a, b) => (b.createdAt ?? DateTime.now())
            .compareTo(a.createdAt ?? DateTime.now()),
      );

    for (final c in fresh) {
      // Both of us called each other at the same moment: the call from the
      // lower user id survives.
      if (state.phase == CallPhase.outgoing && c.callerId == state.peerUid) {
        if (c.callerId.compareTo(_myUid) < 0) {
          final mine = state.callId;
          if (mine != null) {
            unawaited(_signaling.cancel(mine).catchError((_) => false));
          }
          _beginIncoming(c);
        }
        continue;
      }
      if (_isFree) {
        _beginIncoming(c);
      } else {
        unawaited(_signaling.markBusy(c.id).catchError((_) => false));
      }
    }
  }

  void _beginIncoming(IncomingCall c) {
    _teardown();
    _resetFlags();
    _callId = c.id;
    _isCaller = false;
    state = CallState(
      phase: CallPhase.incoming,
      type: c.type,
      callId: c.id,
      peerUid: c.callerId,
      peerName: c.callerName,
      speakerOn: c.type == CallType.video,
    );
    if (ref.read(profileProvider).value?.notificationsOn ?? true) {
      CallDeviceService.startRinging();
    }
    _ringTimer = Timer(CallConfig.ringTimeout, () => _onRingTimeout(c.id));
    _callSub = _signaling
        .watchCall(c.id)
        .listen(_onCallDoc, onError: (_) => _goIdle());
  }

  Future<void> accept() async {
    if (state.phase != CallPhase.incoming) return;
    final callId = state.callId!;
    final token = _token;
    CallDeviceService.stopRinging();
    _ringTimer?.cancel();
    state = state.copyWith(phase: CallPhase.connecting);

    try {
      if (!await RtcService.ensurePermissions(video: !state.isVoice)) {
        unawaited(_signaling.decline(callId).catchError((_) => false));
        if (token == _token) _finish(CallEndReason.permissionDenied);
        return;
      }
      if (token != _token) return;
      await _startMedia(callId);
      if (token != _token) return;

      _accepted = true;
      final signal = _lastSignal;
      if (signal != null) _calleeHandle(signal);
    } catch (_) {
      if (token == _token) _fail(CallEndReason.failed);
    }
  }

  // ------------------------------------------------------------ both sides

  Future<void> _startMedia(String callId) async {
    final video = !state.isVoice;
    await CallDeviceService.startSession(state.peerName, video: video);
    final rtc = RtcService();
    _rtc = rtc;
    rtc.onLocalCandidate = (c) {
      if (_rtc != rtc) return;
      _signaling.addCandidate(callId, _myUid, c).catchError((_) {});
    };
    rtc.onLink = (s) {
      if (_rtc == rtc) _onLink(s);
    };
    rtc.onStats = (s) {
      if (_rtc == rtc) _onStats(s);
    };
    rtc.onRemoteVideo = () {
      if (_rtc == rtc) state = state.copyWith(remoteReady: true);
    };
    await rtc.start(video: video);
    if (_rtc != rtc) return;
    _candidateSub = _signaling
        .watchCandidates(callId, excluding: _myUid)
        .listen(rtc.addRemoteCandidate, onError: (_) {});
  }

  void _onCallDoc(CallSignal s) {
    if (_isFree) return;
    _lastSignal = s;

    switch (s.status) {
      case CallStatus.declined:
        if (_isCaller) _finish(CallEndReason.declined);
        return;
      case CallStatus.busy:
        if (_isCaller) _finish(CallEndReason.busy);
        return;
      case CallStatus.missed:
        if (_isCaller) {
          _finish(CallEndReason.noAnswer);
        } else {
          _goIdle();
        }
        return;
      case CallStatus.cancelled:
        if (!_isCaller) _goIdle();
        return;
      case CallStatus.ended:
        _finish(CallEndReason.ended);
        return;
      case CallStatus.failed:
        _finish(CallEndReason.connectionLost);
        return;
      case CallStatus.ringing:
      case CallStatus.accepted:
        break;
    }

    if (_isCaller) {
      _callerHandle(s);
    } else {
      _calleeHandle(s);
    }
  }

  void _callerHandle(CallSignal s) {
    final answer = s.answer;
    if (s.status != CallStatus.accepted || answer == null) return;
    final n = (answer['n'] as num?)?.toInt() ?? 1;
    if (n <= _appliedAnswer || n != _offerN) return;
    _appliedAnswer = n;
    unawaited(_applyAnswer(answer, n));
  }

  Future<void> _applyAnswer(Map<String, dynamic> answer, int n) async {
    final token = _token;
    try {
      await _rtc?.setRemote(
        RTCSessionDescription(answer['sdp'] as String?, answer['type'] as String?),
      );
      if (token != _token) return;
      if (n == 1) {
        _ringTimer?.cancel();
        state = state.copyWith(phase: CallPhase.connecting);
        _connectTimer = Timer(CallConfig.connectTimeout, _onConnectTimeout);
      }
    } catch (_) {
      if (token == _token) _fail(CallEndReason.failed);
    }
  }

  void _calleeHandle(CallSignal s) {
    final offer = s.offer;
    if (!_accepted || offer == null || _negotiating) return;
    final n = (offer['n'] as num?)?.toInt() ?? 1;
    if (n <= _handledOffer) return;
    unawaited(_answerOffer(offer, n));
  }

  Future<void> _answerOffer(Map<String, dynamic> offer, int n) async {
    final token = _token;
    final callId = state.callId;
    final rtc = _rtc;
    if (callId == null || rtc == null) return;
    _negotiating = true;
    try {
      await rtc.setRemote(
        RTCSessionDescription(offer['sdp'] as String?, offer['type'] as String?),
      );
      final answer = await rtc.createAnswer();
      if (token != _token) return;
      _handledOffer = n;
      if (n == 1) {
        final ok = await _signaling.answer(callId, answer, n);
        if (token != _token) return;
        if (!ok) {
          _goIdle();
          return;
        }
        _connectTimer = Timer(CallConfig.connectTimeout, _onConnectTimeout);
      } else {
        await _signaling.updateAnswer(callId, answer, n);
      }
    } catch (_) {
      if (token == _token) _fail(CallEndReason.failed);
    } finally {
      _negotiating = false;
    }
  }

  // --------------------------------------------------------------- link/quality

  void _onLink(RtcLinkState s) {
    switch (s) {
      case RtcLinkState.connecting:
        break;
      case RtcLinkState.connected:
        _graceTimer?.cancel();
        _reconnectTimer?.cancel();
        _connectTimer?.cancel();
        if (state.phase == CallPhase.connecting) {
          _clock
            ..reset()
            ..start();
          _tickTimer?.cancel();
          _tickTimer = Timer.periodic(const Duration(seconds: 1), (_) {
            state = state.copyWith(elapsed: _clock.elapsed);
          });
          state = state.copyWith(phase: CallPhase.active);
        } else if (state.phase == CallPhase.reconnecting) {
          state = state.copyWith(phase: CallPhase.active, reconnectLeft: 0);
        }
      case RtcLinkState.disconnected:
        if (state.phase == CallPhase.active) {
          _graceTimer?.cancel();
          _graceTimer = Timer(CallConfig.dropGrace, _startReconnect);
        }
      case RtcLinkState.failed:
        if (state.phase == CallPhase.active) {
          _graceTimer?.cancel();
          _startReconnect();
        } else if (state.phase == CallPhase.connecting) {
          _fail(CallEndReason.failed);
        }
    }
  }

  void _startReconnect() {
    if (state.phase != CallPhase.active) return;
    _reconnectLeft = CallConfig.reconnectTimeout.inSeconds;
    state = state.copyWith(
      phase: CallPhase.reconnecting,
      reconnectLeft: _reconnectLeft,
    );
    if (_isCaller) unawaited(_restartIce());
    final retryEvery = CallConfig.reconnectRetryEvery.inSeconds;
    _reconnectTimer?.cancel();
    _reconnectTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      _reconnectLeft--;
      if (_reconnectLeft <= 0) {
        t.cancel();
        _fail(CallEndReason.connectionLost);
        return;
      }
      if (_isCaller && _reconnectLeft % retryEvery == 0) {
        unawaited(_restartIce());
      }
      state = state.copyWith(reconnectLeft: _reconnectLeft);
    });
  }

  Future<void> _restartIce() async {
    final callId = state.callId;
    final rtc = _rtc;
    if (callId == null || rtc == null) return;
    try {
      _offerN++;
      final offer = await rtc.createRestartOffer();
      await _signaling.setOffer(callId, offer, _offerN);
    } catch (_) {
      // The next retry will try again.
    }
  }

  void _onStats(StatsSample sample) {
    if (state.phase != CallPhase.active) return;
    _samples.add(sample);
    if (_samples.length > 30) _samples.removeAt(0);
    final level = evaluateQuality(_samples, previous: state.quality);
    if (level == state.quality) return;
    state = state.copyWith(quality: level);
    // Only video has anything to lower or pause.
    if (!state.isVoice) unawaited(_rtc?.applyQuality(level) ?? Future<void>.value());
  }

  // ----------------------------------------------------------------- timers

  Future<void> _onRingTimeout(String id) async {
    if (state.callId != id) return;
    var marked = true;
    try {
      marked = await _signaling.markMissed(id);
    } catch (_) {}
    if (!marked || state.callId != id) return;
    if (_isCaller) {
      _finish(CallEndReason.noAnswer);
    } else {
      _goIdle();
    }
  }

  void _onConnectTimeout() {
    if (state.phase == CallPhase.connecting) _fail(CallEndReason.failed);
  }

  // --------------------------------------------------------------- controls

  void toggleMute() {
    final muted = !state.muted;
    _rtc?.setMuted(muted);
    state = state.copyWith(muted: muted);
  }

  void toggleCamera() {
    if (state.isVoice) return;
    final off = !state.cameraOff;
    _rtc?.setCameraOn(!off);
    state = state.copyWith(cameraOff: off);
  }

  Future<void> toggleSpeaker() async {
    final on = !state.speakerOn;
    state = state.copyWith(speakerOn: on);
    await _rtc?.setSpeaker(on);
  }

  Future<void> flipCamera() async {
    if (state.isVoice) return;
    await _rtc?.flip();
    state = state.copyWith(frontCamera: !state.frontCamera);
  }

  Future<void> hangUp() async {
    final id = state.callId;
    final phase = state.phase;
    if (phase == CallPhase.idle) return;
    if (phase == CallPhase.ended) {
      dismiss();
      return;
    }
    _goIdle(); // tear down first, so we don't react to our own update
    if (id == null) return;
    try {
      switch (phase) {
        case CallPhase.outgoing:
          if (!await _signaling.cancel(id)) {
            await _signaling.finish(id, CallStatus.ended);
          }
        case CallPhase.incoming:
          await _signaling.decline(id);
        case CallPhase.connecting:
        case CallPhase.active:
        case CallPhase.reconnecting:
          await _signaling.finish(id, CallStatus.ended);
        case CallPhase.idle:
        case CallPhase.ended:
          break;
      }
    } catch (_) {}
  }

  void dismiss() {
    if (state.phase == CallPhase.ended) state = const CallState();
  }

  // ---------------------------------------------------------------- cleanup

  void _fail(CallEndReason reason) {
    final id = state.callId;
    if (id != null) {
      unawaited(_signaling.finish(id, CallStatus.failed).catchError((_) {}));
    }
    _finish(reason);
  }

  void _finish(CallEndReason reason) {
    final id = state.callId;
    final uid = state.peerUid;
    final name = state.peerName;
    final type = state.type;
    _teardown();
    state = CallState(
      phase: CallPhase.ended,
      type: type,
      callId: id,
      peerUid: uid,
      peerName: name,
      endReason: reason,
    );
  }

  void _goIdle() {
    _teardown();
    state = const CallState();
  }

  void _resetFlags() {
    _isCaller = false;
    _accepted = false;
    _negotiating = false;
    _offerN = 0;
    _appliedAnswer = 0;
    _handledOffer = 0;
    _reconnectLeft = 0;
    _lastSignal = null;
    _samples.clear();
    _clock
      ..stop()
      ..reset();
  }

  void _teardown() {
    _token++;
    _ringTimer?.cancel();
    _connectTimer?.cancel();
    _graceTimer?.cancel();
    _reconnectTimer?.cancel();
    _tickTimer?.cancel();
    _ringTimer = null;
    _connectTimer = null;
    _graceTimer = null;
    _reconnectTimer = null;
    _tickTimer = null;
    _callSub?.cancel();
    _callSub = null;
    _candidateSub?.cancel();
    _candidateSub = null;
    final rtc = _rtc;
    _rtc = null;
    if (rtc != null) unawaited(rtc.close());
    CallDeviceService.stopRinging();
    unawaited(CallDeviceService.stopSession());
    _callId = null;
  }
}

final callControllerProvider =
    NotifierProvider<CallController, CallState>(CallController.new);