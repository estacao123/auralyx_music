import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

class AuralyxTheme {
  AuralyxTheme._();

  static ThemeData get darkTheme {
    final base = ThemeData(brightness: Brightness.dark, useMaterial3: true);

    return base.copyWith(
      scaffoldBackgroundColor: AuralyxColors.voidBlack,
      primaryColor: AuralyxColors.primary,
      colorScheme: const ColorScheme.dark(
        primary: AuralyxColors.primary,
        secondary: AuralyxColors.accent,
        surface: AuralyxColors.surface,
        error: AuralyxColors.error,
        onPrimary: AuralyxColors.voidBlack,
        onSecondary: AuralyxColors.voidBlack,
        onSurface: AuralyxColors.textPrimary,
      ),
      // Fonte do Design System: Inter
      textTheme: GoogleFonts.interTextTheme(base.textTheme).apply(
        bodyColor: AuralyxColors.textPrimary,
        displayColor: AuralyxColors.textPrimary,
      ),
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      iconTheme: const IconThemeData(color: AuralyxColors.textPrimary),
    );
  }
}
