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
}