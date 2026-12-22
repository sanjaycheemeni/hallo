import 'dart:async';

import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/presence_service.dart';
import 'auth_controller.dart';
import 'friends_controller.dart';

final presenceServiceProvider = Provider<PresenceService>(
  (ref) => PresenceService(FirebaseDatabase.instance),
);

/// One friend's online state. A friend whose status can't be read counts as offline.
final friendOnlineProvider = StreamProvider.family<bool, String>(
  (ref, uid) => ref.watch(presenceServiceProvider).watchOnline(uid),
);

/// The friends who are online right now.
final onlineUidsProvider = Provider<Set<String>>((ref) {
  final friends = ref.watch(friendsProvider).value ?? const [];
  return {
    for (final f in friends)
      if (ref.watch(friendOnlineProvider(f.uid)).value == true) f.uid,
  };
});

class _LifecycleObserver with WidgetsBindingObserver {
  _LifecycleObserver(this.onChange);

  final void Function(AppLifecycleState state) onChange;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) => onChange(state);
}

/// Keeps my own status correct. HomeShell watches this once.
final presenceDriverProvider = Provider<void>((ref) {
  final uid = ref.watch(authStateProvider).value?.uid;
  final showOnline =
      ref.watch(profileProvider.select((p) => p.value?.showOnline));
  if (uid == null || showOnline == null) return;

  final service = ref.watch(presenceServiceProvider);
  final start = WidgetsBinding.instance.lifecycleState;
  var foreground = start != AppLifecycleState.paused &&
      start != AppLifecycleState.detached;
  var connected = false;

  void apply() {
    if (!connected) return;
    service.setOnline(uid, showOnline && foreground).catchError((_) {});
  }

  final observer = _LifecycleObserver((state) {
    if (state == AppLifecycleState.resumed) {
      foreground = true;
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      foreground = false;
    } else {
      return; // "inactive" happens briefly, for example for permission prompts
    }
    apply();
  });
  WidgetsBinding.instance.addObserver(observer);

  // Runs again after every reconnect, because the server resets my status
  // when the connection drops.
  final sub = service.connected.listen((isConnected) {
    connected = isConnected;
    apply();
  });

  ref.onDispose(() {
    WidgetsBinding.instance.removeObserver(observer);
    sub.cancel();
  });
});