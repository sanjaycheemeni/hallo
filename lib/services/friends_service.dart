import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/friend_request.dart';
import '../models/user_profile.dart';
import '../utils/ids.dart';

class FriendException implements Exception {
  FriendException(this.message);
  final String message;
}

class FriendsService {
  FriendsService(this._auth, this._db);

  final FirebaseAuth _auth;
  final FirebaseFirestore _db;

  User get _me => _auth.currentUser!;

  Future<void> sendRequest(String email) async {
    final clean = email.trim().toLowerCase();
    if (clean.isEmpty) throw FriendException('Enter your friend’s email.');
    if (clean == _me.email?.toLowerCase()) {
      throw FriendException('That’s your own email.');
    }

    final index = await _db.collection('emailIndex').doc(clean).get();
    if (!index.exists) {
      throw FriendException('No Hallo account found for this email.');
    }
    final friendUid = index.data()!['uid'] as String;

    final friendship =
        await _db.collection('friendships').doc(pairIdOf(_me.uid, friendUid)).get();
    if (friendship.exists) throw FriendException('You are already friends.');

    final sent = _db.collection('friendRequests').doc('${_me.uid}_$friendUid');
    if ((await sent.get()).exists) {
      throw FriendException('Request already sent.');
    }
    final reverse =
        await _db.collection('friendRequests').doc('${friendUid}_${_me.uid}').get();
    if (reverse.exists) {
      throw FriendException(
        'This person already sent you a request. Check your requests.',
      );
    }

    await sent.set({
      'from': _me.uid,
      'to': friendUid,
      'fromName': _me.displayName ?? '',
      'fromEmail': _me.email ?? '',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> accept(FriendRequest r) async {
    final batch = _db.batch();
    batch.set(_db.collection('friendships').doc(pairIdOf(r.fromUid, _me.uid)), {
      'members': [r.fromUid, _me.uid]..sort(),
      'createdAt': FieldValue.serverTimestamp(),
    });
    batch.delete(_db.collection('friendRequests').doc(r.id));
    await batch.commit();
  }

  Future<void> decline(FriendRequest r) =>
      _db.collection('friendRequests').doc(r.id).delete();

  Stream<List<FriendRequest>> watchIncoming(String uid) => _db
      .collection('friendRequests')
      .where('to', isEqualTo: uid)
      .snapshots()
      .map((s) => s.docs.map((d) => FriendRequest.fromMap(d.id, d.data())).toList());

  /// Friends' profiles, sorted by name. Follows friendships and each profile live.
  Stream<List<UserProfile>> watchFriends(String uid) {
    late final StreamController<List<UserProfile>> controller;
    StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? idsSub;
    final subs = <String, StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>>{};
    final profiles = <String, UserProfile>{};

    void emit() {
      if (controller.isClosed) return;
      controller.add(
        profiles.values.toList()
          ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase())),
      );
    }

    controller = StreamController<List<UserProfile>>(
      onListen: () {
        idsSub = _db
            .collection('friendships')
            .where('members', arrayContains: uid)
            .snapshots()
            .listen((snap) {
          final ids = snap.docs
              .map((d) =>
                  (d.data()['members'] as List).cast<String>().firstWhere((m) => m != uid))
              .toSet();

          for (final gone in subs.keys.where((k) => !ids.contains(k)).toList()) {
            subs.remove(gone)!.cancel();
            profiles.remove(gone);
          }
          for (final id in ids) {
            if (subs.containsKey(id)) continue;
            subs[id] = _db.collection('users').doc(id).snapshots().listen((s) {
              final data = s.data();
              if (data == null) {
                profiles.remove(id);
              } else {
                profiles[id] = UserProfile.fromMap(id, data);
              }
              emit();
            }, onError: (_) {});
          }
          emit();
        }, onError: controller.addError);
      },
      onCancel: () async {
        await idsSub?.cancel();
        for (final s in subs.values) {
          await s.cancel();
        }
      },
    );
    return controller.stream;
  }
}