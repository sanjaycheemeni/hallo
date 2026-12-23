import 'package:hallo/core/avatars.dart';

import '../utils/validators.dart';

class UserProfile {
  const UserProfile({
    required this.uid,
    required this.name,
    required this.email,
    this.avatar = 0,
    this.showOnline = true,
    this.notificationsOn = true,
    this.isVerified = false,
  });

  final String uid;
  final String name;
  final String email;

  /// 1 to 10 for a chosen avatar, 0 for initials.
  final int avatar;
  final bool showOnline;
  final bool notificationsOn;
  final bool isVerified;

  String get initials => initialsOf(name);

  factory UserProfile.fromMap(String uid, Map<String, dynamic> m) {
    final a = (m['avatar'] as num?)?.toInt() ?? 0;
    return UserProfile(
      uid: uid,
      name: (m['name'] as String?) ?? '',
      email: (m['email'] as String?) ?? '',
      avatar: isValidAvatar(a) ? a : 0,
      showOnline: (m['showOnline'] as bool?) ?? true,
      notificationsOn: (m['notificationsOn'] as bool?) ?? true,
      isVerified: (m['isVerified'] as bool?) ?? false,
    );
  }
}
