import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Exact design tokens for SkillBridge AI (Linear x Notion x Discord dark aesthetic).
class SkillBridgeColors {
  SkillBridgeColors._();

  static const Color obsidianBackground = Color(0xFF090A0F);
  static const Color surfaceCard = Color(0xFF13151F);
  static const Color surfaceCardHover = Color(0xFF1B1E2B);
  static const Color borderGlass = Color(0x1AFFFFFF); // 10% White border
  static const Color accentIndigo = Color(0xFF6366F1);
  static const Color accentIndigoGlow = Color(0x4D6366F1);
  static const Color bdappsEmerald = Color(0xFF10B981);
  static const Color bdappsEmeraldGlow = Color(0x4D10B981);
  static const Color streakAmber = Color(0xFFF59E0B);
  static const Color textPrimary = Color(0xFFF8FAFC);
  static const Color textSecondary = Color(0xFF94A3B8);
  static const Color errorRose = Color(0xFFF43F5E);
}

/// Typography tokens based on Inter (Body) & Plus Jakarta Sans (Headers).
class SkillBridgeTypography {
  SkillBridgeTypography._();

  static TextTheme get textTheme {
    return TextTheme(
      displayLarge: GoogleFonts.plusJakartaSans(
        fontSize: 32,
        fontWeight: FontWeight.w800,
        color: SkillBridgeColors.textPrimary,
        height: 1.25,
      ),
      headlineMedium: GoogleFonts.plusJakartaSans(
        fontSize: 24,
        fontWeight: FontWeight.w700,
        color: SkillBridgeColors.textPrimary,
        height: 1.33,
      ),
      titleMedium: GoogleFonts.plusJakartaSans(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: SkillBridgeColors.textPrimary,
        height: 1.33,
      ),
      bodyLarge: GoogleFonts.inter(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        color: SkillBridgeColors.textPrimary,
        height: 1.5,
      ),
      bodyMedium: GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: SkillBridgeColors.textSecondary,
        height: 1.43,
      ),
      bodySmall: GoogleFonts.inter(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        color: SkillBridgeColors.textSecondary,
        height: 1.33,
      ),
    );
  }
}

/// Core ThemeData definition for SkillBridge AI.
class SkillBridgeTheme {
  SkillBridgeTheme._();

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: SkillBridgeColors.obsidianBackground,
      colorScheme: const ColorScheme.dark(
        primary: SkillBridgeColors.accentIndigo,
        secondary: SkillBridgeColors.bdappsEmerald,
        surface: SkillBridgeColors.surfaceCard,
        error: SkillBridgeColors.errorRose,
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onSurface: SkillBridgeColors.textPrimary,
      ),
      textTheme: SkillBridgeTypography.textTheme,
      cardTheme: CardTheme(
        color: SkillBridgeColors.surfaceCard,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: SkillBridgeColors.borderGlass, width: 1),
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: SkillBridgeColors.obsidianBackground.withOpacity(0.8),
        elevation: 0,
        centerTitle: false,
        titleTextStyle: SkillBridgeTypography.textTheme.titleMedium,
        iconTheme: const IconThemeData(color: SkillBridgeColors.textPrimary),
      ),
    );
  }
}
