import 'package:flutter/material.dart';
import 'package:hallo/core/avatars.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../utils/validators.dart';

/// Round control with a label underneath. [active] turns it dark,
/// for example when the mic is muted.
class CallButton extends StatelessWidget {
  const CallButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.active = false,
    this.background,
    this.foreground,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final bool active;
  final Color? background;
  final Color? foreground;

  @override
  Widget build(BuildContext context) {
    final bg = background ??
        (active ? context.colors.onSurface : context.hallo.callControl);
    final fg = foreground ??
        (active ? context.colors.surface : context.hallo.onCall);

    return Semantics(
      button: true,
      label: label,
      child: ExcludeSemantics(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Material(
              color: bg,
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: onTap,
                child: SizedBox(
                  width: 64,
                  height: 64,
                  child: Icon(icon, color: fg, size: 26),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.sm - 2),
            Text(label, style: context.text.bodySmall),
          ],
        ),
      ),
    );
  }
}
class CallAvatar extends StatelessWidget {
  const CallAvatar({
    super.key,
    required this.name,
    this.avatar = 0,
    this.size = 150,
  });

  final String name;
  final int avatar;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: context.colors.primary,
      ),
      child: isValidAvatar(avatar)
          ? Image.asset(
              avatarAsset(avatar),
              fit: BoxFit.cover,
              width: double.infinity,
              height: double.infinity,
            )
          : Text(
              initialsOf(name),
              style: context.text.displaySmall?.copyWith(fontSize: size * 0.37),
            ),
    );
  }
}

/// Avatar, name and a line of status text.
class CallerHeader extends StatelessWidget {
  const CallerHeader({
    super.key,
    required this.name,
    required this.status,
    this.avatar = 0,
    this.isVerified = false
  });

  final String name;
  final String status;
  final int avatar;
  final bool isVerified;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CallAvatar(name: name, avatar: avatar),
        const SizedBox(height: AppSpacing.lg),
        Text(name, style: context.text.headlineMedium),
        const SizedBox(height: AppSpacing.sm),
        Text(status, style: context.text.bodyMedium),
      ],
    );
  }
}

class CallBanner extends StatelessWidget {
  const CallBanner({
    super.key,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: context.hallo.dangerTint,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Row(
        children: [
          Icon(
            Icons.signal_wifi_statusbar_connected_no_internet_4_rounded,
            size: 20,
            color: context.colors.error,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(child: Text(message, style: context.text.bodySmall)),
          if (actionLabel != null)
            TextButton(onPressed: onAction, child: Text(actionLabel!)),
        ],
      ),
    );
  }
}