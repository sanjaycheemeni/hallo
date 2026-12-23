import 'package:flutter/material.dart';

import '../../core/avatars.dart';
import '../../theme/app_colors.dart';
import '../../utils/validators.dart';

class UserAvatar extends StatelessWidget {
  const UserAvatar({
    super.key,
    required this.name,
    required this.seed,
    this.avatar = 0,
    this.size = 48,
    this.circle = false,
    this.borderWidth = 0,
  });

  final String name;
  final String seed;
  final int avatar;
  final double size;
  final bool circle;
  final double borderWidth;

  @override
  Widget build(BuildContext context) {
    final initials = Text(
      initialsOf(name),
      style: context.text.titleMedium?.copyWith(
        fontSize: size * 0.32,
        fontWeight: FontWeight.w800,
      ),
    );

    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: context.hallo.avatarTint(seed),
        borderRadius: BorderRadius.circular(circle ? size / 2 : size * 0.25),
        border: borderWidth > 0
            ? Border.all(color: context.colors.surface, width: borderWidth)
            : null,
      ),
      child: isValidAvatar(avatar)
          ? Image.asset(
              avatarAsset(avatar),
              fit: BoxFit.cover,
              width: double.infinity,
              height: double.infinity,
              errorBuilder: (_, __, ___) => initials,
            )
          : initials,
    );
  }
}

class OnlineAvatar extends StatelessWidget {
  const OnlineAvatar({
    super.key,
    required this.name,
    required this.seed,
    required this.online,
    this.avatar = 0,
    this.size = 48,
  });

  final String name;
  final String seed;
  final bool online;
  final int avatar;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          UserAvatar(name: name, seed: seed, avatar: avatar, size: size),
          Positioned(
            right: -2,
            bottom: -2,
            child: Container(
              width: size * 0.3,
              height: size * 0.3,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: online ? context.hallo.online : context.hallo.offline,
                border: Border.all(color: context.colors.surface, width: 2),
              ),
            ),
          ),
        ],
      ),
    );
  }
}