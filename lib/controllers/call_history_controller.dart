import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/call_record.dart';
import '../models/user_profile.dart';
import '../services/call_history_service.dart';
import 'auth_controller.dart';

final callHistoryServiceProvider = Provider<CallHistoryService>(
  (ref) => CallHistoryService(FirebaseFirestore.instance),
);

final callHistoryProvider = StreamProvider<List<CallRecord>>((ref) {
  final uid = ref.watch(authStateProvider).value?.uid;
  if (uid == null) return const Stream.empty();
  return ref.watch(callHistoryServiceProvider).watch(uid);
});

/// Temporary: used by the "Add samples" button.
Future<void> addSampleCalls(
  WidgetRef ref, {
  required UserProfile me,
  required List<UserProfile> friends,
}) =>
    ref.read(callHistoryServiceProvider).addSamples(
          myUid: me.uid,
          myName: me.name,
          others: [for (final f in friends) (uid: f.uid, name: f.name)],
        );