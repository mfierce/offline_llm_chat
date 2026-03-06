import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

class AppTheme {
  // Dark colors
  static const _darkBgDeepNavy = Color(0xFF0A0E1A);
  static const _darkBgSurface = Color(0xFF111827);
  static const _darkBgCard = Color(0xFF1A2235);
  static const _darkBgCardHover = Color(0xFF1E2A40);
  static const _darkAccentBlue = Color(0xFF2563EB);
  static const _darkAccentBlueBright = Color(0xFF3B82F6);
  static const _darkAccentBlueLight = Color(0xFF60A5FA);
  static const _darkBorderColor = Color(0xFF1E3A5F);
  static const _darkTextPrimary = Color(0xFFE2E8F0);
  static const _darkTextSecondary = Color(0xFF94A3B8);
  static const _darkTextMuted = Color(0xFF475569);
  static const _darkMessageBubbleBg = Color(0xFF1A2235);
  static const _darkUserBubbleBg = Color(0xFF1D4ED8);
  static const _darkInputBg = Color(0xFF111827);
  static const _darkDividerColor = Color(0xFF1E293B);

  // Light colors
  static const _lightBgDeepNavy = Color(0xFFF1F5F9);
  static const _lightBgSurface = Color(0xFFFFFFFF);
  static const _lightBgCard = Color(0xFFFFFFFF);
  static const _lightBgCardHover = Color(0xFFF8FAFC);
  static const _lightAccentBlue = Color(0xFF1D4ED8);
  static const _lightAccentBlueBright = Color(0xFF2563EB);
  static const _lightAccentBlueLight = Color(0xFF3B82F6);
  static const _lightBorderColor = Color(0xFFE2E8F0);
  static const _lightTextPrimary = Color(0xFF0F172A);
  static const _lightTextSecondary = Color(0xFF475569);
  static const _lightTextMuted = Color(0xFF64748B);
  static const _lightMessageBubbleBg = Color(0xFFF8FAFC);
  static const _lightUserBubbleBg = Color(0xFF2563EB);
  static const _lightInputBg = Color(0xFFFFFFFF);
  static const _lightDividerColor = Color(0xFFE2E8F0);

  static final AppColors _darkAppColors = AppColors(
    bgDeepNavy: _darkBgDeepNavy,
    bgSurface: _darkBgSurface,
    bgCard: _darkBgCard,
    bgCardHover: _darkBgCardHover,
    accentBlue: _darkAccentBlue,
    accentBlueBright: _darkAccentBlueBright,
    accentBlueLight: _darkAccentBlueLight,
    borderColor: _darkBorderColor,
    textPrimary: _darkTextPrimary,
    textSecondary: _darkTextSecondary,
    textMuted: _darkTextMuted,
    messageBubbleBg: _darkMessageBubbleBg,
    userBubbleBg: _darkUserBubbleBg,
    inputBg: _darkInputBg,
    dividerColor: _darkDividerColor,
  );

  static final AppColors _lightAppColors = AppColors(
    bgDeepNavy: _lightBgDeepNavy,
    bgSurface: _lightBgSurface,
    bgCard: _lightBgCard,
    bgCardHover: _lightBgCardHover,
    accentBlue: _lightAccentBlue,
    accentBlueBright: _lightAccentBlueBright,
    accentBlueLight: _lightAccentBlueLight,
    borderColor: _lightBorderColor,
    textPrimary: _lightTextPrimary,
    textSecondary: _lightTextSecondary,
    textMuted: _lightTextMuted,
    messageBubbleBg: _lightMessageBubbleBg,
    userBubbleBg: _lightUserBubbleBg,
    inputBg: _lightInputBg,
    dividerColor: _lightDividerColor,
  );

  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: _darkBgDeepNavy,
      colorScheme: const ColorScheme.dark(
        primary: _darkAccentBlue,
        secondary: _darkAccentBlueBright,
        surface: _darkBgSurface,
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onSurface: _darkTextPrimary,
      ),
      textTheme: GoogleFonts.spaceGroteskTextTheme(
        ThemeData.dark().textTheme,
      ).apply(
        bodyColor: _darkTextPrimary,
        displayColor: _darkTextPrimary,
      ),
      iconTheme: const IconThemeData(color: _darkTextSecondary),
      dividerColor: _darkDividerColor,
      appBarTheme: AppBarTheme(
        backgroundColor: _darkBgDeepNavy,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: GoogleFonts.spaceGrotesk(
          color: _darkTextPrimary,
          fontSize: 17,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.3,
        ),
        iconTheme: const IconThemeData(color: _darkTextSecondary, size: 22),
      ),
      extensions: <ThemeExtension<dynamic>>[
        _darkAppColors,
      ],
    );
  }

  static ThemeData get lightTheme {
    return ThemeData(
      brightness: Brightness.light,
      scaffoldBackgroundColor: _lightBgDeepNavy,
      colorScheme: const ColorScheme.light(
        primary: _lightAccentBlue,
        secondary: _lightAccentBlueBright,
        surface: _lightBgSurface,
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onSurface: _lightTextPrimary,
      ),
      textTheme: GoogleFonts.spaceGroteskTextTheme(
        ThemeData.light().textTheme,
      ).apply(
        bodyColor: _lightTextPrimary,
        displayColor: _lightTextPrimary,
      ),
      iconTheme: const IconThemeData(color: _lightTextSecondary),
      dividerColor: _lightDividerColor,
      appBarTheme: AppBarTheme(
        backgroundColor: _lightBgDeepNavy,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: GoogleFonts.spaceGrotesk(
          color: _lightTextPrimary,
          fontSize: 17,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.3,
        ),
        iconTheme: const IconThemeData(color: _lightTextSecondary, size: 22),
      ),
      extensions: <ThemeExtension<dynamic>>[
        _lightAppColors,
      ],
    );
  }
}
