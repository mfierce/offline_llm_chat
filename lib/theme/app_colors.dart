import 'package:flutter/material.dart';

class AppColors extends ThemeExtension<AppColors> {
  final Color bgDeepNavy;
  final Color bgSurface;
  final Color bgCard;
  final Color bgCardHover;
  final Color accentBlue;
  final Color accentBlueBright;
  final Color accentBlueLight;
  final Color borderColor;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color messageBubbleBg;
  final Color userBubbleBg;
  final Color inputBg;
  final Color dividerColor;

  const AppColors({
    required this.bgDeepNavy,
    required this.bgSurface,
    required this.bgCard,
    required this.bgCardHover,
    required this.accentBlue,
    required this.accentBlueBright,
    required this.accentBlueLight,
    required this.borderColor,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.messageBubbleBg,
    required this.userBubbleBg,
    required this.inputBg,
    required this.dividerColor,
  });

  @override
  ThemeExtension<AppColors> copyWith({
    Color? bgDeepNavy,
    Color? bgSurface,
    Color? bgCard,
    Color? bgCardHover,
    Color? accentBlue,
    Color? accentBlueBright,
    Color? accentBlueLight,
    Color? borderColor,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? messageBubbleBg,
    Color? userBubbleBg,
    Color? inputBg,
    Color? dividerColor,
  }) {
    return AppColors(
      bgDeepNavy: bgDeepNavy ?? this.bgDeepNavy,
      bgSurface: bgSurface ?? this.bgSurface,
      bgCard: bgCard ?? this.bgCard,
      bgCardHover: bgCardHover ?? this.bgCardHover,
      accentBlue: accentBlue ?? this.accentBlue,
      accentBlueBright: accentBlueBright ?? this.accentBlueBright,
      accentBlueLight: accentBlueLight ?? this.accentBlueLight,
      borderColor: borderColor ?? this.borderColor,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      messageBubbleBg: messageBubbleBg ?? this.messageBubbleBg,
      userBubbleBg: userBubbleBg ?? this.userBubbleBg,
      inputBg: inputBg ?? this.inputBg,
      dividerColor: dividerColor ?? this.dividerColor,
    );
  }

  @override
  ThemeExtension<AppColors> lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) {
      return this;
    }
    return AppColors(
      bgDeepNavy: Color.lerp(bgDeepNavy, other.bgDeepNavy, t)!,
      bgSurface: Color.lerp(bgSurface, other.bgSurface, t)!,
      bgCard: Color.lerp(bgCard, other.bgCard, t)!,
      bgCardHover: Color.lerp(bgCardHover, other.bgCardHover, t)!,
      accentBlue: Color.lerp(accentBlue, other.accentBlue, t)!,
      accentBlueBright: Color.lerp(accentBlueBright, other.accentBlueBright, t)!,
      accentBlueLight: Color.lerp(accentBlueLight, other.accentBlueLight, t)!,
      borderColor: Color.lerp(borderColor, other.borderColor, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      messageBubbleBg: Color.lerp(messageBubbleBg, other.messageBubbleBg, t)!,
      userBubbleBg: Color.lerp(userBubbleBg, other.userBubbleBg, t)!,
      inputBg: Color.lerp(inputBg, other.inputBg, t)!,
      dividerColor: Color.lerp(dividerColor, other.dividerColor, t)!,
    );
  }
}

extension AppColorsExtension on BuildContext {
  AppColors get colors => Theme.of(this).extension<AppColors>()!;
}
