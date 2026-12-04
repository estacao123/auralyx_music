import 'package:flutter/material.dart';

/// Tokens do Design System Auralyx (Figma: "Paleta de Cores").
class AuralyxColors {
  AuralyxColors._();

  // Superfícies
  static const Color voidBlack = Color(0xFF08090B); // Void
  static const Color surface = Color(0xFF17181B); // Surface
  static const Color surfaceElevated = Color(0xFF1F2024);
  static const Color input = Color(0xFF0F1012); // campos dentro de cards
  static const Color border = Color(0xFF26282D);

  // Marca
  static const Color primary = Color(0xFFB77AFF); // Primary
  static const Color accent = Color(0xFF20D6BC); // Accent

  // Tipografia
  static const Color textPrimary = Color(0xFFF5F6FA); // Text
  static const Color textSecondary = Color(0xFFA0A5B5);
  static const Color textMuted = Color(0xFF686D7D);

  // Semânticas
  static const Color error = Color(0xFFFF5277);

  // Gêneros (tela Search)
  static const Color genrePop = Color(0xFFB77AFF);
  static const Color genreHipHop = Color(0xFFFF6B81);
  static const Color genreRock = Color(0xFF17181B);
  static const Color genreElectronic = Color(0xFF20D6BC);
  static const Color genreJazz = Color(0xFFFFC66B);
  static const Color genreChill = Color(0xFF6FA8FF);
}

extension ColorOpacityX on Color {
  /// Equivalente ao withOpacity, sem warnings de depreciação.
  Color o(double opacity) => withAlpha((opacity * 255).round());
}
