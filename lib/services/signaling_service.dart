import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';

import '../core/call_config.dart';
import '../models/call_record.dart';

class IncomingCall {
  const IncomingCall({
    required this.id,
    required this.callerId,
    required this.callerName,
    this.createdAt,
    required this.type,
  });

  final String id;
  final String callerId;
  final String callerName;
  final DateTime? createdAt;
  final CallType type;

  bool get isFresh =>
      createdAt == null ||
      DateTime.now().difference(createdAt!) < CallConfig.staleRing;
}

class CallSignal {
  const CallSignal({required this.status, this.offer, this.answer});

  final CallStatus status;
  final Map<String, dynamic>? offer;
  final Map<String, dynamic>? answer;
}

class SignalingService {
  SignalingService(this._db);

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _calls =>
      _db.collection('calls');

  static const _terminal = {
    'declined',
    'cancelled',
    'missed',
    'busy',
    'ended',
    'failed',
  };

  Future<String> createCall({
    required String callerId,
    required String callerName,
    required String calleeId,
    required String calleeName,
    required CallType type,
  }) async {
    final ref = _calls.doc();
    await ref.set({
      'callerId': callerId,
      'calleeId': calleeId,
      'callerName': callerName,
      'calleeName': calleeName,
      'participants': [callerId, calleeId],
      'status': CallStatus.ringing.name,
      'createdAt': FieldValue.serverTimestamp(),
      'type': type.name,
    });
    return ref.id;
  }

  Map<String, dynamic> _desc(RTCSessionDescription d, int n) => {
    'sdp': d.sdp,
    'type': d.type,
    'n': n,
  };

  Future<void> setOffer(String callId, RTCSessionDescription d, int n) =>
      _calls.doc(callId).update({'offer': _desc(d, n)});

  Future<void> updateAnswer(String callId, RTCSessionDescription d, int n) =>
      _calls.doc(callId).update({'answer': _desc(d, n)});

  /// First answer. Returns false if the call is no longer ringing.
  Future<bool> answer(String callId, RTCSessionDescription d, int n) =>
      _ifRinging(callId, {
        'answer': _desc(d, n),
        'status': CallStatus.accepted.name,
        'answeredAt': FieldValue.serverTimestamp(),
      });

  Future<bool> decline(String callId) => _end(callId, CallStatus.declined);
  Future<bool> cancel(String callId) => _end(callId, CallStatus.cancelled);
  Future<bool> markMissed(String callId) => _end(callId, CallStatus.missed);
  Future<bool> markBusy(String callId) => _end(callId, CallStatus.busy);

  Future<bool> _end(String callId, CallStatus status) => _ifRinging(callId, {
    'status': status.name,
    'endedAt': FieldValue.serverTimestamp(),
  });

  Future<bool> _ifRinging(String callId, Map<String, dynamic> changes) =>
      _db.runTransaction<bool>((tx) async {
        final ref = _calls.doc(callId);
        final snap = await tx.get(ref);
        if (snap.data()?['status'] != CallStatus.ringing.name) return false;
        tx.update(ref, changes);
        return true;
      });

  /// Ends a ringing or accepted call. Does nothing if it already ended.
  Future<void> finish(String callId, CallStatus status) =>
      _db.runTransaction<void>((tx) async {
        final ref = _calls.doc(callId);
        final snap = await tx.get(ref);
        final current = snap.data()?['status'] as String?;
        if (current == null || _terminal.contains(current)) return;
        tx.update(ref, {
          'status': status.name,
          'endedAt': FieldValue.serverTimestamp(),
        });
      });

  Stream<CallSignal> watchCall(String callId) =>
      _calls.doc(callId).snapshots().where((s) => s.exists).map((s) {
        final m = s.data()!;
        return CallSignal(
          status:
              CallStatus.values.asNameMap()[m['status']] ?? CallStatus.failed,
          offer: (m['offer'] as Map?)?.cast<String, dynamic>(),
          answer: (m['answer'] as Map?)?.cast<String, dynamic>(),
        );
      });

  Stream<List<IncomingCall>> watchIncoming(String uid) => _calls
      .where('calleeId', isEqualTo: uid)
      .where('status', isEqualTo: CallStatus.ringing.name)
      .snapshots()
      .map(
        (s) => s.docs.map((d) {
          final m = d.data();
          return IncomingCall(
            type: m['type'] == 'voice' ? CallType.voice : CallType.video,
            id: d.id,
            callerId: m['callerId'] as String,
            callerName: (m['callerName'] as String?) ?? '',
            createdAt: (m['createdAt'] as Timestamp?)?.toDate(),
          );
        }).toList(),
      );

  Future<void> addCandidate(String callId, String from, RTCIceCandidate c) =>
      _calls.doc(callId).collection('candidates').add({
        'from': from,
        'candidate': c.candidate,
        'sdpMid': c.sdpMid,
        'sdpMLineIndex': c.sdpMLineIndex,
      });

  Stream<RTCIceCandidate> watchCandidates(
    String callId, {
    required String excluding,
  }) => _calls
      .doc(callId)
      .collection('candidates')
      .snapshots()
      .expand(
        (snap) => snap.docChanges
            .where((c) => c.type == DocumentChangeType.added)
            .map((c) => c.doc.data()!)
            .where((d) => d['from'] != excluding)
            .map(
              (d) => RTCIceCandidate(
                d['candidate'] as String?,
                d['sdpMid'] as String?,
                d['sdpMLineIndex'] as int?,
              ),
            ),
      );
}
