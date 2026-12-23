import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hallo/models/blocked_user.dart';

import '../models/friend_request.dart';
import '../models/user_profile.dart';
import '../services/auth_service.dart';
import '../services/friends_service.dart';
import 'auth_controller.dart';

final friendsServiceProvider = Provider<FriendsService>(
  (ref) => FriendsService(FirebaseAuth.instance, FirebaseFirestore.instance),
);

final friendsProvider = StreamProvider<List<UserProfile>>((ref) {
  final uid = ref.watch(authStateProvider).value?.uid;
  if (uid == null) return const Stream.empty();
  return ref.watch(friendsServiceProvider).watchFriends(uid);
});

final requestsProvider = StreamProvider<List<FriendRequest>>((ref) {
  final uid = ref.watch(authStateProvider).value?.uid;
  if (uid == null) return const Stream.empty();
  return ref.watch(friendsServiceProvider).watchIncoming(uid);
});

class FriendsController {
  FriendsController(this._service);

  final FriendsService _service;

  /// Each method returns an error message, or null when it worked.
  Future<String?> sendRequest(String email) =>
      _run(() => _service.sendRequest(email));
  Future<String?> accept(FriendRequest r) => _run(() => _service.accept(r));
  Future<String?> decline(FriendRequest r) => _run(() => _service.decline(r));
  Future<String?> unfriend(String friendUid) =>
      _run(() => _service.unfriend(friendUid));

  Future<String?> block(String friendUid, String name) =>
      _run(() => _service.block(friendUid, name));

  Future<String?> unblock(String blockedUid) =>
      _run(() => _service.unblock(blockedUid));

  Future<String?> _run(Future<void> Function() action) async {
    try {
      await action();
      return null;
    } on FriendException catch (e) {
      return e.message;
    } catch (e) {
      return authErrorMessage(e);
    }
  }
}

final friendsControllerProvider = Provider<FriendsController>(
  (ref) => FriendsController(ref.watch(friendsServiceProvider)),
);

/// A friend's chosen avatar, or 0 for initials.
final friendAvatarProvider = Provider.family<int, String>((ref, uid) {
  final friends = ref.watch(friendsProvider).value ?? const [];
  for (final f in friends) {
    if (f.uid == uid) return f.avatar;
  }
  return 0;
});

final blockedUsersProvider = StreamProvider<List<BlockedUser>>((ref) {
  final uid = ref.watch(authStateProvider).value?.uid;
  if (uid == null) return const Stream.empty();
  return ref.watch(friendsServiceProvider).watchBlocked(uid);
});
