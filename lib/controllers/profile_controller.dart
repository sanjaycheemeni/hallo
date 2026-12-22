import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';

import '../services/auth_service.dart';
import '../services/profile_service.dart';

class ProfileController {
  ProfileController(this._service);

  final ProfileService _service;

  static const maxNameLength = 40;

  /// Each method returns an error message, or null when it worked.
  Future<String?> updateName(String name) async {
    final clean = name.trim();
    if (clean.isEmpty) return 'Please enter your name.';
    if (clean.length > maxNameLength) return 'Name is too long.';
    try {
      await _service.updateName(clean);
      return null;
    } catch (e) {
      return authErrorMessage(e);
    }
  }

  Future<String?> setShowOnline(bool value) async {
    try {
      await _service.setShowOnline(value);
      return null;
    } catch (e) {
      return authErrorMessage(e);
    }
  }

  Future<String?> setNotifications(bool value) async {
    try {
      if (value) {
        final status = await Permission.notification.request();
        if (!status.isGranted) {
          return 'Allow notifications in your phone settings to get call alerts.';
        }
      }
      await _service.setNotifications(value);
      return null;
    } catch (e) {
      return authErrorMessage(e);
    }
  }

  Future<void> openPermissionSettings() => openAppSettings();
}

final profileControllerProvider = Provider<ProfileController>(
  (ref) => ProfileController(
    ProfileService(FirebaseAuth.instance, FirebaseFirestore.instance),
  ),
);