const int avatarCount = 10;

/// 0 means "no avatar, show initials".
bool isValidAvatar(int n) => n >= 1 && n <= avatarCount;

String avatarAsset(int n) => 'assets/images/avatars/avathar_$n.png'; // assets/images/avatars/avathar_1.png