import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../widgets/user_avatar.dart';

class ProfileHeader extends StatelessWidget {
  const ProfileHeader({
    super.key,
    required this.name,
    required this.uid,
    required this.onEdit,
    required this.avatar,
  });

  final String name;
  final String uid;
  final VoidCallback onEdit;
  final int avatar;

  static const double _height = 118;
  static const double _avatar = 112;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.lg + 8),
              child: Container(
                height: _height,
                width: double.infinity,
                color: context.hallo.profileHeader,
                child: Stack(
                  children: [
                    Positioned(
                      top: -40,
                      right: -30,
                      width: 140,
                      height: 140,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: context.hallo.profileHeaderAccent,
                        ),
                      ),
                    ),
                    Positioned(
                      left: AppSpacing.lg - 4,
                      top: AppSpacing.lg - 4,
                      child: Text(
                        'My profile',
                        style: context.text.titleMedium?.copyWith(
                          color: context.colors.onPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              bottom: -_avatar / 2,
              left: 0,
              right: 0,
              child: Center(
                child: GestureDetector(
                  onTap: onEdit,
                  child: SizedBox(
                    width: _avatar,
                    height: _avatar,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        UserAvatar(
                          name: name,
                          seed: uid,
                          size: _avatar,
                          borderWidth: 3,
                          avatar: avatar,
                        ),
                        // Positioned(
                        //   right: -8,
                        //   bottom: -8,
                        //   child: Container(
                        //     width: 38,
                        //     height: 38,
                        //     decoration: BoxDecoration(
                        //       color: context.colors.primary,
                        //       borderRadius: BorderRadius.circular(
                        //         AppRadius.md - 2,
                        //       ),
                        //       border: Border.all(
                        //         color: context.colors.surface,
                        //         width: 3,
                        //       ),
                        //     ),
                        //     child: Icon(
                        //       Icons.edit_outlined,
                        //       size: 16,
                        //       color: context.colors.onSurface,
                        //     ),
                        //   ),
                        // ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: _avatar / 2 + AppSpacing.md),
      ],
    );
  }
}
