import '../utils/validators.dart';

class UserProfile {
  const UserProfile({
    required this.uid,
    required this.name,
    required this.email,
    this.showOnline = true,
    this.notificationsOn = true,
  });

  final String uid;
  final String name;
  final String email;
  final bool showOnline;
  final bool notificationsOn;

  String get initials => initialsOf(name);

  factory UserProfile.fromMap(String uid, Map<String, dynamic> m) =>
      UserProfile(
        uid: uid,
        name: (m['name'] as String?) ?? '',
        email: (m['email'] as String?) ?? '',
        showOnline: (m['showOnline'] as bool?) ?? true,
        notificationsOn: (m['notificationsOn'] as bool?) ?? true,
      );
}