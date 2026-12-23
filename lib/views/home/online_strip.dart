import 'package:flutter/material.dart';

import '../../models/user_profile.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../widgets/user_avatar.dart';

class OnlineStrip extends StatelessWidget {
  const OnlineStrip({super.key, required this.friends, required this.onTap});

  final List<UserProfile> friends;
  final ValueChanged<UserProfile> onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 88,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: friends.length,
        separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.md),
        itemBuilder: (_, i) {
          final f = friends[i];
          return GestureDetector(
            onTap: () => onTap(f),
            child: Column(
              children: [
                OnlineAvatar(name: f.name, seed: f.uid, online: true, size: 56,avatar: f.avatar,),
                const SizedBox(height: AppSpacing.xs + 2),
                Text(f.name.split(' ').first, style: context.text.bodySmall),
              ],
            ),
          );
        },
      ),
    );
  }
}