import 'package:flutter/material.dart';

/// All color constants used throughout HueX.
/// Never hardcode colors anywhere else in the app.
/// Always reference from here.
abstract class AppColors {
  // ── Brand ───────────────────────────────────────
  static const Color primary = Color(0xFF54C5F8);
  static const Color secondary = Color(0xFF00E5B4);
  static const Color accent = Color(0xFFB39DDB);

  // ── Background ──────────────────────────────────
  static const Color background = Color(0xFF0A0A0F);
  static const Color surface = Color(0xFF13131A);
  static const Color surfaceElevated = Color(0xFF1C1C26);

  // ── Text ────────────────────────────────────────
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFAAAAAA);
  static const Color textDisabled = Color(0xFF555555);

  // ── Border ──────────────────────────────────────
  static const Color border = Color(0xFF1E1E2A);
  static const Color borderHighlight = Color(0xFF2A2A3A);

  // ── Status ──────────────────────────────────────
  static const Color success = Color(0xFF00E5B4);
  static const Color error = Color(0xFFFF5252);
  static const Color warning = Color(0xFFFFB74D);
  static const Color info = Color(0xFF54C5F8);

  // ── Gradient ────────────────────────────────────
  static const LinearGradient brandGradient = LinearGradient(
    colors: [primary, secondary],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient darkGradient = LinearGradient(
    colors: [background, surface],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  // ── Palette Card Accents (cycle through these) ──
  static const List<Color> paletteAccents = [
    primary,
    secondary,
    accent,
    warning,
    Color(0xFFFF7043),
  ];
}
