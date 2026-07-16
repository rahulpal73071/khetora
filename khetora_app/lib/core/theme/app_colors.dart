import 'package:flutter/material.dart';

/// Khetora brand palette - agriculture-inspired: green primary, earth-brown
/// accent, white background, rounded cards. Kept as a single source of
/// truth so every screen stays visually consistent.
class AppColors {
  AppColors._();

  // Primary - Green (growth, agriculture)
  static const Color primary = Color(0xFF2E7D32);
  static const Color primaryDark = Color(0xFF1B5E20);
  static const Color primaryLight = Color(0xFF66BB6A);
  static const Color primarySurface = Color(0xFFE8F5E9);

  // Accent - Earth Brown
  static const Color accent = Color(0xFF8D6E63);
  static const Color accentDark = Color(0xFF5D4037);
  static const Color accentLight = Color(0xFFD7CCC8);

  // Neutrals
  static const Color background = Color(0xFFFFFFFF);
  static const Color surface = Color(0xFFF8F9F7);
  static const Color cardBorder = Color(0xFFE0E0E0);

  static const Color textPrimary = Color(0xFF1B1B1B);
  static const Color textSecondary = Color(0xFF6B6B6B);
  static const Color textHint = Color(0xFF9E9E9E);

  // Semantic
  static const Color success = Color(0xFF2E7D32);
  static const Color warning = Color(0xFFF9A825);
  static const Color error = Color(0xFFC62828);
  static const Color info = Color(0xFF1565C0);

  // Weather-specific accents
  static const Color sunny = Color(0xFFFFA000);
  static const Color rainy = Color(0xFF1976D2);
  static const Color cloudy = Color(0xFF78909C);
}
