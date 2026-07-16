import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// Returns the correct font family for the given locale, per the product
/// spec: Poppins for English, Noto Sans Devanagari for Hindi, Noto Sans
/// Gurmukhi for Punjabi. Every TextTheme in the app is built through this
/// so switching language in Settings re-themes all text automatically.
TextTheme buildTextTheme(String languageCode) {
  final base = _baseTextThemeFor(languageCode);
  return base.copyWith(
    displayLarge: base.displayLarge?.copyWith(fontWeight: FontWeight.w700, color: AppColors.textPrimary),
    headlineMedium: base.headlineMedium?.copyWith(fontWeight: FontWeight.w700, color: AppColors.textPrimary, fontSize: 24),
    headlineSmall: base.headlineSmall?.copyWith(fontWeight: FontWeight.w600, color: AppColors.textPrimary, fontSize: 20),
    titleLarge: base.titleLarge?.copyWith(fontWeight: FontWeight.w600, color: AppColors.textPrimary, fontSize: 18),
    titleMedium: base.titleMedium?.copyWith(fontWeight: FontWeight.w500, color: AppColors.textPrimary, fontSize: 16),
    bodyLarge: base.bodyLarge?.copyWith(fontWeight: FontWeight.w400, color: AppColors.textPrimary, fontSize: 16),
    bodyMedium: base.bodyMedium?.copyWith(fontWeight: FontWeight.w400, color: AppColors.textSecondary, fontSize: 14),
    labelLarge: base.labelLarge?.copyWith(fontWeight: FontWeight.w600, fontSize: 16),
  );
}

TextTheme _baseTextThemeFor(String languageCode) {
  switch (languageCode) {
    case 'hi':
      return GoogleFonts.notoSansDevanagariTextTheme();
    case 'pa':
      return GoogleFonts.notoSansGurmukhiTextTheme();
    case 'en':
    default:
      return GoogleFonts.poppinsTextTheme();
  }
}
