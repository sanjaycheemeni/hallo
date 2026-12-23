import 'package:flutter/material.dart';

import 'app_colors.dart';

abstract final class AppButtonStyles {
  /// "Get started" on the welcome screen.
  static final greenPill = FilledButton.styleFrom(
    backgroundColor: AppColors.green,
    foregroundColor: AppColors.ink,
    shape: const StadiumBorder(),
  );

  /// "Log out" on the profile screen.
  static final dangerSoft = FilledButton.styleFrom(
    backgroundColor: AppColors.dangerTint,
    foregroundColor: AppColors.danger,
  );

  /// Outlined pill for dark backgrounds, such as "Log in" on the welcome screen.
  static final outlineOnDark = OutlinedButton.styleFrom(
    foregroundColor: AppColors.white,
    side: const BorderSide(color: Color(0x55FFFFFF)),
    shape: const StadiumBorder(),
  );

  /// Outlined pill for light backgrounds, such as "Log in" on the welcome screen.
  static final outlinePill = OutlinedButton.styleFrom(
    foregroundColor: AppColors.ink,
    side: const BorderSide(color: AppColors.offline),
    shape: const StadiumBorder(),
  );
}
