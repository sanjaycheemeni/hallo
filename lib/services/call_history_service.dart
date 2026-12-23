import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/call_record.dart';

class CallHistoryService {
  CallHistoryService(this._db);

  final FirebaseFirestore _db;

  Stream<List<CallRecord>> watch(String uid, {int limit = 50}) => _db
      .collection('calls')
      .where('participants', arrayContains: uid)
      .orderBy('createdAt', descending: true)
      .limit(limit)
      .snapshots()
      .map((s) => s.docs.map((d) => CallRecord.fromMap(d.id, d.data())).toList());

  /// Temporary: writes fake calls so the screen can be tested.
  Future<void> addSamples({
    required String myUid,
    required String myName,
    required List<({String uid, String name})> others,
  }) async {
    final people = others.isEmpty
        ? [(uid: 'sample-friend', name: 'Sample Friend')]
        : others;
    final now = DateTime.now();

    // (who calls, status, minutes ago, talk seconds or null)
    final specs = <(bool, CallStatus, int, int?)>[
      (true, CallStatus.ended, 12, 134),
      (false, CallStatus.missed, 95, null),
      (false, CallStatus.ended, 60 * 26, 482),
      (true, CallStatus.missed, 60 * 27, null),
      (false, CallStatus.declined, 60 * 24 * 3, null),
      (true, CallStatus.busy, 60 * 24 * 9, null),
    ];

    final batch = _db.batch();
    for (var i = 0; i < specs.length; i++) {
      final (outgoing, status, minutesAgo, talk) = specs[i];
      final other = people[i % people.length];
      final start = now.subtract(Duration(minutes: minutesAgo));
      batch.set(_db.collection('calls').doc(), {
        'callerId': outgoing ? myUid : other.uid,
        'calleeId': outgoing ? other.uid : myUid,
        'callerName': outgoing ? myName : other.name,
        'calleeName': outgoing ? other.name : myName,
        'participants': [myUid, other.uid],
        'status': status.name,
        'createdAt': Timestamp.fromDate(start),
        if (talk != null) ...{
          'answeredAt': Timestamp.fromDate(start.add(const Duration(seconds: 8))),
          'endedAt': Timestamp.fromDate(start.add(Duration(seconds: 8 + talk))),
        },
      });
    }
    await batch.commit();
  }
}