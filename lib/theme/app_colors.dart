import 'package:flutter/material.dart';

/// The only place hex colors are written. Sampled from the design PDF,
/// except `muted`, `offline` and `onboardingMuted`, which are my estimates.
abstract final class AppColors {
  // Brand
  static const green = Color(0xFF4FA65B);
  static const greenLight = Color(0xFF6CC478);
  static const greenDark = Color(0xFF17734A);
  static const softGray = Color(0xFFE8EAE3);

  // Neutrals
  static const ink = Color(0xFF232323);
  static const inkButton = Color(0xFF17191C);
  static const white = Color(0xFFFFFFFF);
  static const background = Color(0xFFF6F7F2);
  static const callBackground = Color(0xFFF9FBEC);
  static const controlTint = Color(0xFFEDF1D9);
  static const muted = Color(0xFF6B7075);
  static const offline = Color(0xFF9AA0A6);
  static const onboardingMuted = Color(0xFF4B4B4B);

  // Danger
  static const danger = Color(0xFFC92A48);
  static const dangerTint = Color(0xFFFCE8EC);

  // Soft tints used for avatars and icon backgrounds
  static const mint = Color(0xFFBFE3C4);
  static const sky = Color(0xFFCFE4FA);
  static const sand = Color(0xFFFBE3B5);
  static const rose = Color(0xFFF7D5E2);
  static const lilac = Color(0xFFE3DDF6);
  static const mintIcon = Color(0xFFDDF0DC);

  static const avatarTints = [mint, sky, sand, rose, lilac];

  /// Same person always gets the same tint.
  static Color avatarTintFor(String seed) =>
      avatarTints[seed.hashCode.abs() % avatarTints.length];
}

/// Hallo-specific colors that Material's ColorScheme has no slot for.
class HalloColors {
  const HalloColors._();
  static const standard = HalloColors._();

  Color get online => AppColors.green;
  Color get offline => AppColors.offline;
  Color get onboardingBackground => AppColors.ink;
  Color get callBackground => AppColors.callBackground;
  Color get callControl => AppColors.controlTint;
  Color get onCall => AppColors.ink;
  Color get endCall => AppColors.danger;
  Color get acceptCall => AppColors.greenDark;
  Color get dangerTint => AppColors.dangerTint;
  Color get onboardingAccent => AppColors.greenLight;
  Color get onboardingPill => AppColors.callBackground;
  Color get navBar => AppColors.inkButton;
  Color get navIcon => AppColors.white;
  Color get navActive => AppColors.green;

  Color get profileHeader => AppColors.inkButton;
  Color get profileHeaderAccent => AppColors.green;
  Color get cardShadow => const Color(0x14000000);
  Color get tileLilac => AppColors.lilac;
  Color get tileMint => AppColors.mintIcon;
  Color get tileSky => AppColors.sky;
  Color get tileRose => AppColors.rose;
  Color avatarTint(String seed) => AppColors.avatarTintFor(seed);

  Color get addButton => AppColors.inkButton;
  Color get friendCallOff => const Color(0xFFEDEEE9);
  Color get selfView => AppColors.ink;
  Color get welcomeGray => AppColors.softGray;

  Color get onboardingGlow => AppColors.green.withValues(alpha: 0.16);
  Color get onboardingRing => AppColors.green.withValues(alpha: 0.35);

  Color get welcomeAccent => AppColors.greenDark;
  Color get welcomeGlow => AppColors.mint.withValues(alpha: 0.55);
  Color get welcomeCorner => AppColors.mint.withValues(alpha: 0.35);
  Color get linkGreen => AppColors.greenDark;
  Color get tileSand => AppColors.sand;
}

/// Short helpers so screens never write Theme.of(context) in full.
extension HalloThemeContext on BuildContext {
  ColorScheme get colors => Theme.of(this).colorScheme;
  TextTheme get text => Theme.of(this).textTheme;
  HalloColors get hallo => HalloColors.standard;
}
