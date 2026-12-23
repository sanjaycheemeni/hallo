import 'package:cloud_firestore/cloud_firestore.dart';

enum CallStatus {
  ringing,
  accepted,
  declined,
  cancelled,
  missed,
  busy,
  ended,
  failed,
}

enum CallType { voice, video }

class CallSummary {
  const CallSummary({
    required this.outgoing,
    required this.label,
    this.missed = false,
  });

  final bool outgoing;
  final String label;
  final bool missed;
}

class CallRecord {
  const CallRecord({
    required this.id,
    required this.callerId,
    required this.calleeId,
    required this.callerName,
    required this.calleeName,
    required this.status,
    required this.createdAt,
    this.answeredAt,
    this.endedAt,
    this.type = CallType.video,
  });

  final String id;
  final String callerId;
  final String calleeId;
  final String callerName;
  final String calleeName;
  final CallStatus status;
  final DateTime createdAt;
  final DateTime? answeredAt;
  final DateTime? endedAt;
  final CallType type;

  bool isOutgoing(String me) => callerId == me;
  String otherUid(String me) => isOutgoing(me) ? calleeId : callerId;
  String otherName(String me) => isOutgoing(me) ? calleeName : callerName;

  Duration? get duration => (answeredAt != null && endedAt != null)
      ? endedAt!.difference(answeredAt!)
      : null;

  CallSummary summarize(String me) {
    final out = isOutgoing(me);
    if (answeredAt != null) {
      return CallSummary(outgoing: out, label: out ? 'Outgoing' : 'Incoming');
    }
    switch (status) {
      case CallStatus.declined:
        return CallSummary(outgoing: out, label: 'Declined');
      case CallStatus.busy:
        return CallSummary(outgoing: out, label: 'Busy');
      case CallStatus.failed:
        return CallSummary(outgoing: out, label: 'Couldn’t connect');
      case CallStatus.cancelled:
        return CallSummary(
          outgoing: out,
          label: out ? 'Cancelled' : 'Missed',
          missed: !out,
        );
      default:
        return CallSummary(
          outgoing: out,
          label: out ? 'No answer' : 'Missed',
          missed: !out,
        );
    }
  }

  factory CallRecord.fromMap(String id, Map<String, dynamic> m) {
    DateTime? time(String key) => (m[key] as Timestamp?)?.toDate();
    return CallRecord(
      id: id,
      callerId: m['callerId'] as String,
      calleeId: m['calleeId'] as String,
      callerName: (m['callerName'] as String?) ?? '',
      calleeName: (m['calleeName'] as String?) ?? '',
      status: CallStatus.values.asNameMap()[m['status']] ?? CallStatus.failed,
      createdAt: time('createdAt') ?? DateTime.now(),
      answeredAt: time('answeredAt'),
      endedAt: time('endedAt'),
      type: m['type'] == 'voice' ? CallType.voice : CallType.video,
    );
  }
}
