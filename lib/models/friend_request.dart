class FriendRequest {
  const FriendRequest({
    required this.id,
    required this.fromUid,
    required this.fromName,
    required this.fromEmail,
  });

  final String id;
  final String fromUid;
  final String fromName;
  final String fromEmail;

  String get displayName => fromName.isEmpty ? fromEmail : fromName;

  factory FriendRequest.fromMap(String id, Map<String, dynamic> m) =>
      FriendRequest(
        id: id,
        fromUid: m['from'] as String,
        fromName: (m['fromName'] as String?) ?? '',
        fromEmail: (m['fromEmail'] as String?) ?? '',
      );
}