import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // ── Cyberpunk Color Palette ──
  static const Color bgVoid = Color(0xFF0A0A0F);
  static const Color bgCard = Color(0xFF12121A);
  static const Color bgMuted = Color(0xFF1C1C2E);
  static const Color border = Color(0xFF2A2A3A);
  static const Color inputBg = Color(0xFF12121A);

  // Neon accents
  static const Color neonGreen = Color(0xFF00FF88);
  static const Color neonMagenta = Color(0xFFFF00FF);
  static const Color neonCyan = Color(0xFF00D4FF);
  static const Color neonRed = Color(0xFFFF3366);

  // Text
  static const Color textPrimary = Color(0xFFE0E0E0);
  static const Color textSecondary = Color(0xFF8B8BA3);
  static const Color textMuted = Color(0xFF6B7280);

  // ── Gradients ──
  static const LinearGradient bgGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF0A0A0F), Color(0xFF0F0A18), Color(0xFF0A0F14)],
    stops: [0.0, 0.5, 1.0],
  );

  static const LinearGradient neonGradient = LinearGradient(
    colors: [neonGreen, neonCyan],
  );

  static const LinearGradient magentaGradient = LinearGradient(
    colors: [neonMagenta, neonCyan],
  );

  // ── Shadows / Neon Glow ──
  static List<BoxShadow> neonGlow(Color color, {double blur = 20, double spread = 0}) {
    return [
      BoxShadow(color: color.withValues(alpha: 0.4), blurRadius: blur * 0.5, spreadRadius: spread),
      BoxShadow(color: color.withValues(alpha: 0.15), blurRadius: blur, spreadRadius: spread),
    ];
  }

  static List<BoxShadow> neonGlowSm(Color color) => neonGlow(color, blur: 8);
  static List<BoxShadow> neonGlowLg(Color color) => neonGlow(color, blur: 40, spread: 2);

  // ── Typography helpers ──
  static TextStyle headingStyle({double fontSize = 24, Color color = textPrimary}) {
    return GoogleFonts.orbitron(
      fontSize: fontSize,
      fontWeight: FontWeight.w700,
      color: color,
      letterSpacing: 3,
    );
  }

  static TextStyle bodyStyle({double fontSize = 14, Color color = textSecondary}) {
    return GoogleFonts.jetBrainsMono(
      fontSize: fontSize,
      fontWeight: FontWeight.w400,
      color: color,
      letterSpacing: 0.5,
      height: 1.6,
    );
  }

  static TextStyle labelStyle({double fontSize = 11, Color color = textMuted}) {
    return GoogleFonts.shareTechMono(
      fontSize: fontSize,
      color: color,
      letterSpacing: 2,
    );
  }

  // ── Theme Data ──
  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: bgVoid,
      colorScheme: const ColorScheme.dark(
        primary: neonGreen,
        secondary: neonMagenta,
        tertiary: neonCyan,
        surface: bgCard,
        error: neonRed,
      ),
      textTheme: TextTheme(
        displayLarge: GoogleFonts.orbitron(
          fontSize: 48, fontWeight: FontWeight.w900, color: textPrimary,
          letterSpacing: 4,
        ),
        displayMedium: GoogleFonts.orbitron(
          fontSize: 36, fontWeight: FontWeight.w700, color: textPrimary,
          letterSpacing: 3,
        ),
        headlineMedium: GoogleFonts.orbitron(
          fontSize: 22, fontWeight: FontWeight.w700, color: textPrimary,
          letterSpacing: 2,
        ),
        titleLarge: GoogleFonts.orbitron(
          fontSize: 18, fontWeight: FontWeight.w600, color: textPrimary,
          letterSpacing: 1.5,
        ),
        titleMedium: GoogleFonts.jetBrainsMono(
          fontSize: 15, fontWeight: FontWeight.w500, color: textPrimary,
          letterSpacing: 1,
        ),
        bodyLarge: GoogleFonts.jetBrainsMono(
          fontSize: 15, fontWeight: FontWeight.w400, color: textSecondary,
          letterSpacing: 0.5,
        ),
        bodyMedium: GoogleFonts.jetBrainsMono(
          fontSize: 13, fontWeight: FontWeight.w400, color: textSecondary,
          letterSpacing: 0.5,
        ),
        labelLarge: GoogleFonts.shareTechMono(
          fontSize: 13, fontWeight: FontWeight.w600, color: textPrimary,
          letterSpacing: 2,
        ),
        labelSmall: GoogleFonts.shareTechMono(
          fontSize: 10, color: textMuted,
          letterSpacing: 2,
        ),
      ),
      iconTheme: const IconThemeData(color: textSecondary, size: 22),
      cardTheme: const CardThemeData(
        color: bgCard,
        elevation: 0,
        shape: RoundedRectangleBorder(),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: Colors.transparent,
        selectedItemColor: neonGreen,
        unselectedItemColor: textMuted,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: neonGreen,
        inactiveTrackColor: neonGreen.withValues(alpha: 0.12),
        thumbColor: neonGreen,
        overlayColor: neonGreen.withValues(alpha: 0.1),
        trackHeight: 3,
        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
      ),
      useMaterial3: true,
    );
  }
}

/// Custom clipper for cyberpunk chamfered / corner-cut shapes.
class CyberChamferClipper extends CustomClipper<Path> {
  final double cut;

  const CyberChamferClipper({this.cut = 12});

  @override
  Path getClip(Size size) {
    final c = min(cut, min(size.width, size.height) / 3);
    return Path()
      ..moveTo(0, c)
      ..lineTo(c, 0)
      ..lineTo(size.width - c, 0)
      ..lineTo(size.width, c)
      ..lineTo(size.width, size.height - c)
      ..lineTo(size.width - c, size.height)
      ..lineTo(c, size.height)
      ..lineTo(0, size.height - c)
      ..close();
  }

  @override
  bool shouldReclip(CyberChamferClipper old) => old.cut != cut;
}
