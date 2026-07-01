/// App-wide constants for HueX.
abstract class AppConstants {
  // ── App Info ────────────────────────────────────
  static const String appName = 'HueX';
  static const String appTagline = 'Extract colors from anything';
  static const String appVersion = '1.0.0';

  // ── Color Extraction ────────────────────────────
  static const int maxColorsPerPalette = 10; // ← updated from 5

  static const int imageResizeWidth = 800;
  static const int imageResizeHeight = 800;

  // ── Hive ────────────────────────────────────────
  static const String paletteBoxName = 'palettes';
  static const int paletteModelTypeId = 0;

  // ── Storage ─────────────────────────────────────
  static const int maxHistoryCount = 100;

  // ── Animation Durations ─────────────────────────
  static const Duration animFast = Duration(milliseconds: 150);
  static const Duration animNormal = Duration(milliseconds: 250);
  static const Duration animSlow = Duration(milliseconds: 400);

  // ── UI ──────────────────────────────────────────
  static const double borderRadiusSmall = 8.0;
  static const double borderRadiusMedium = 12.0;
  static const double borderRadiusLarge = 16.0;
  static const double borderRadiusXL = 24.0;

  static const double paddingSmall = 8.0;
  static const double paddingMedium = 16.0;
  static const double paddingLarge = 24.0;
  static const double paddingXL = 32.0;

  // ── Snackbar Messages ───────────────────────────
  static const String hexCopied = 'Hex code copied!';
  static const String rgbCopied = 'RGB value copied!';
  static const String cssCopied = 'CSS variable copied!';
  static const String paletteSaved = 'Palette saved to history';
  static const String paletteDeleted = 'Palette removed';
  static const String extractionError =
      'Could not extract colors. Try a different image.';
  static const String permissionDenied =
      'Permission denied. Please enable in Settings.';
}