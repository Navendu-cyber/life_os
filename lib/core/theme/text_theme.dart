import 'package:flutter/material.dart';

/// Manrope for headings (geometric, confident — Linear-ish),
/// Inter for body copy (high legibility at small sizes — Notion-ish).
/// Both are bundled as local assets (see assets/fonts/README.md) so there
/// is zero network dependency, unlike calling GoogleFonts.manrope() directly.
class AppTextTheme {
  AppTextTheme._();

  static TextTheme build(Color primary, Color secondary) {
    return TextTheme(
      displayLarge: TextStyle(
        fontFamily: 'Manrope',
        fontWeight: FontWeight.w800,
        fontSize: 34,
        height: 1.15,
        letterSpacing: -0.5,
        color: primary,
      ),
      displayMedium: TextStyle(
        fontFamily: 'Manrope',
        fontWeight: FontWeight.w700,
        fontSize: 28,
        height: 1.2,
        letterSpacing: -0.3,
        color: primary,
      ),
      headlineLarge: TextStyle(
        fontFamily: 'Manrope',
        fontWeight: FontWeight.w700,
        fontSize: 24,
        height: 1.25,
        color: primary,
      ),
      headlineMedium: TextStyle(
        fontFamily: 'Manrope',
        fontWeight: FontWeight.w700,
        fontSize: 20,
        height: 1.3,
        color: primary,
      ),
      titleLarge: TextStyle(
        fontFamily: 'Manrope',
        fontWeight: FontWeight.w600,
        fontSize: 18,
        height: 1.3,
        color: primary,
      ),
      titleMedium: TextStyle(
        fontFamily: 'Manrope',
        fontWeight: FontWeight.w600,
        fontSize: 16,
        height: 1.3,
        color: primary,
      ),
      titleSmall: TextStyle(
        fontFamily: 'Inter',
        fontWeight: FontWeight.w600,
        fontSize: 14,
        height: 1.3,
        color: primary,
      ),
      bodyLarge: TextStyle(
        fontFamily: 'Inter',
        fontWeight: FontWeight.w400,
        fontSize: 16,
        height: 1.5,
        color: primary,
      ),
      bodyMedium: TextStyle(
        fontFamily: 'Inter',
        fontWeight: FontWeight.w400,
        fontSize: 14,
        height: 1.5,
        color: primary,
      ),
      bodySmall: TextStyle(
        fontFamily: 'Inter',
        fontWeight: FontWeight.w400,
        fontSize: 12,
        height: 1.4,
        color: secondary,
      ),
      labelLarge: TextStyle(
        fontFamily: 'Inter',
        fontWeight: FontWeight.w600,
        fontSize: 14,
        height: 1.2,
        color: primary,
      ),
      labelMedium: TextStyle(
        fontFamily: 'Inter',
        fontWeight: FontWeight.w500,
        fontSize: 12,
        height: 1.2,
        color: secondary,
      ),
      labelSmall: TextStyle(
        fontFamily: 'Inter',
        fontWeight: FontWeight.w500,
        fontSize: 11,
        height: 1.2,
        letterSpacing: 0.2,
        color: secondary,
      ),
    );
  }
}
