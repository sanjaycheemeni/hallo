class BlockedUser {
  const BlockedUser({required this.uid, required this.name});

  final String uid;
  final String name;

  factory BlockedUser.fromMap(Map<String, dynamic> m) => BlockedUser(
        uid: (m['blocked'] as String?) ?? '',
        name: (m['name'] as String?) ?? '',
      );
}