import 'package:firebase_database/firebase_database.dart';

class PresenceService {
  PresenceService(this._db);

  final FirebaseDatabase _db;

  Stream<bool> get connected => _db
      .ref('.info/connected')
      .onValue
      .map((e) => e.snapshot.value == true);

  /// Writes my status. Going online also tells the server to mark me
  /// offline if my connection ever drops.
  Future<void> setOnline(String uid, bool online) async {
    final ref = _db.ref('status/$uid');
    if (online) {
      await ref.onDisconnect().set({
        'online': false,
        'lastChanged': ServerValue.timestamp,
      });
    }
    await ref.set({
      'online': online,
      'lastChanged': ServerValue.timestamp,
    });
  }

  Stream<bool> watchOnline(String uid) => _db
      .ref('status/$uid/online')
      .onValue
      .map((e) => e.snapshot.value == true);
}