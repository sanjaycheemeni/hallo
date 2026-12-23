import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ProfileService {
  ProfileService(this._auth, this._db);

  final FirebaseAuth _auth;
  final FirebaseFirestore _db;

  DocumentReference<Map<String, dynamic>> get _doc =>
      _db.collection('users').doc(_auth.currentUser!.uid);

  Future<void> updateProfile({required String name, required int avatar}) async {
    await _doc.update({'name': name, 'avatar': avatar});
    await _auth.currentUser!.updateDisplayName(name);
  }

  Future<void> setShowOnline(bool value) => _doc.update({'showOnline': value});

  Future<void> setNotifications(bool value) =>
      _doc.update({'notificationsOn': value});
}