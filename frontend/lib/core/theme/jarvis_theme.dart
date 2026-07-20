import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class JarvisColors {
  static const Color primaryBlack = Color(0xFF0A0A0F);
  static const Color secondaryBlack = Color(0xFF12121A);
  static const Color surfaceBlack = Color(0xFF1A1A25);
  static const Color cardBlack = Color(0xFF1E1E2E);

  static const Color electricBlue = Color(0xFF0066FF);
  static const Color electricBlueLight = Color(0xFF3388FF);
  static const Color electricBlueDark = Color(0xFF0044CC);

  static const Color cyan = Color(0xFF00D4FF);
  static const Color cyanLight = Color(0xFF66E5FF);
  static const Color cyanDark = Color(0xFF0099CC);

  static const Color glowBlue = Color(0x400066FF);
  static const Color glowCyan = Color(0x4000D4FF);

  static const Color textPrimary = Color(0xFFE0E0E0);
  static const Color textSecondary = Color(0xFF9E9E9E);
  static const Color textAccent = Color(0xFF00D4FF);

  static const Color success = Color(0xFF00E676);
  static const Color warning = Color(0xFFFFAB00);
  static const Color error = Color(0xFFFF5252);
}

class JarvisTheme {
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: const ColorScheme.dark(
        primary: JarvisColors.electricBlue,
        secondary: JarvisColors.cyan,
        surface: JarvisColors.secondaryBlack,
        error: JarvisColors.error,
      ),
      scaffoldBackgroundColor: JarvisColors.primaryBlack,
      textTheme: GoogleFonts.orbitronTextTheme(
        ThemeData.dark().textTheme,
      ).copyWith(
        bodyLarge: GoogleFonts.orbitron(
          color: JarvisColors.textPrimary,
          fontSize: 16,
        ),
        bodyMedium: GoogleFonts.orbitron(
          color: JarvisColors.textSecondary,
          fontSize: 14,
        ),
        bodySmall: GoogleFonts.orbitron(
          color: JarvisColors.textSecondary,
          fontSize: 12,
        ),
        headlineLarge: GoogleFonts.orbitron(
          color: JarvisColors.cyan,
          fontSize: 32,
          fontWeight: FontWeight.bold,
        ),
        headlineMedium: GoogleFonts.orbitron(
          color: JarvisColors.textPrimary,
          fontSize: 24,
          fontWeight: FontWeight.bold,
        ),
        headlineSmall: GoogleFonts.orbitron(
          color: JarvisColors.textPrimary,
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
        titleLarge: GoogleFonts.orbitron(
          color: JarvisColors.electricBlue,
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: GoogleFonts.orbitron(
          color: JarvisColors.cyan,
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
      ),
      cardTheme: CardTheme(
        color: JarvisColors.cardBlack.withOpacity(0.8),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: JarvisColors.electricBlue.withOpacity(0.2),
          ),
        ),
      ),
      iconTheme: const IconThemeData(
        color: JarvisColors.cyan,
      ),
    );
  }

  static List<BoxShadow> get glowShadow => [
        BoxShadow(
          color: JarvisColors.glowCyan,
          blurRadius: 20,
          spreadRadius: 2,
        ),
        BoxShadow(
          color: JarvisColors.glowBlue,
          blurRadius: 40,
          spreadRadius: 5,
        ),
      ];

  static List<BoxShadow> get subtleGlow => [
        BoxShadow(
          color: JarvisColors.glowCyan.withOpacity(0.1),
          blurRadius: 10,
          spreadRadius: 1,
        ),
      ];
}
