import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// RemindMe Dark Design System
/// - Deep charcoal / black background
/// - Dark slate cards
/// - Muted steel blue accent
/// - White and light grey text
/// - Headings: Space Grotesk | Body & UI: Inter
/// - No green, no purple, no bright neon colours.
class RemindMeColors {
  RemindMeColors._();

  static const Color background = Color(0xFF0B0E13);
  static const Color surfaceCard = Color(0xFF141921);
  static const Color surfaceElevated = Color(0xFF1B222D);
  static const Color borderSubtle = Color(0xFF232B36);

  static const Color steelBlue = Color(0xFF4EA8DE);
  static const Color steelBlueMuted = Color(0xFF355C7D);
  static const Color steelBlueDeep = Color(0xFF1E3448);

  static const Color textPrimary = Color(0xFFF1F5F9);
  static const Color textSecondary = Color(0xFF94A3B8);
  static const Color textMuted = Color(0xFF64748B);

  // Neutral slate/amber tones for warnings/destructive without green/purple/neon
  static const Color warningMuted = Color(0xFFD49A56);
  static const Color dangerMuted = Color(0xFFC96A6A);
}

class RemindMeTheme {
  RemindMeTheme._();

  static ThemeData dark() {
    final baseText = GoogleFonts.interTextTheme(ThemeData.dark().textTheme).apply(
      bodyColor: RemindMeColors.textPrimary,
      displayColor: RemindMeColors.textPrimary,
    );

    final headingStyle = GoogleFonts.spaceGrotesk(
      color: RemindMeColors.textPrimary,
      fontWeight: FontWeight.w700,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: RemindMeColors.background,
      colorScheme: const ColorScheme.dark(
        primary: RemindMeColors.steelBlue,
        onPrimary: RemindMeColors.background,
        secondary: RemindMeColors.steelBlueMuted,
        onSecondary: RemindMeColors.textPrimary,
        surface: RemindMeColors.surfaceCard,
        onSurface: RemindMeColors.textPrimary,
        error: RemindMeColors.dangerMuted,
        onError: RemindMeColors.textPrimary,
      ),
      textTheme: baseText.copyWith(
        headlineLarge: headingStyle.copyWith(fontSize: 28, letterSpacing: -0.5),
        headlineMedium: headingStyle.copyWith(fontSize: 22, letterSpacing: -0.3),
        headlineSmall: headingStyle.copyWith(fontSize: 18, fontWeight: FontWeight.w600),
        titleLarge: headingStyle.copyWith(fontSize: 17, fontWeight: FontWeight.w600),
        titleMedium: baseText.titleMedium?.copyWith(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: RemindMeColors.textPrimary,
        ),
        bodyLarge: baseText.bodyLarge?.copyWith(
          fontSize: 15,
          color: RemindMeColors.textPrimary,
        ),
        bodyMedium: baseText.bodyMedium?.copyWith(
          fontSize: 14,
          color: RemindMeColors.textSecondary,
        ),
        labelLarge: baseText.labelLarge?.copyWith(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: RemindMeColors.textPrimary,
        ),
      ),
      cardTheme: CardThemeData(
        color: RemindMeColors.surfaceCard,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: RemindMeColors.borderSubtle, width: 1),
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: RemindMeColors.background,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: headingStyle.copyWith(fontSize: 20),
        iconTheme: const IconThemeData(color: RemindMeColors.textPrimary),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: RemindMeColors.surfaceCard,
        hintStyle: const TextStyle(color: RemindMeColors.textMuted),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: RemindMeColors.borderSubtle),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: RemindMeColors.borderSubtle),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: RemindMeColors.steelBlue, width: 1.5),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: RemindMeColors.steelBlue,
          foregroundColor: RemindMeColors.background,
          elevation: 0,
          minimumSize: const Size(double.infinity, 50),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(25),
          ),
          textStyle: GoogleFonts.inter(
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: RemindMeColors.textPrimary,
          side: const BorderSide(color: RemindMeColors.borderSubtle),
          minimumSize: const Size(double.infinity, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: RemindMeColors.surfaceCard,
        selectedItemColor: RemindMeColors.steelBlue,
        unselectedItemColor: RemindMeColors.textMuted,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
      dividerTheme: const DividerThemeData(
        color: RemindMeColors.borderSubtle,
        thickness: 1,
      ),
    );
  }
}
