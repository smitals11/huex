import 'package:flutter/material.dart';

/// Utility functions for color conversion and analysis.
/// All methods are static — no need to instantiate this class.
abstract class ColorUtils {
  /// Convert a [Color] to a hex string e.g. #FF5733
  static String toHex(Color color) =>
      '#${color.value.toRadixString(16).substring(2).toUpperCase()}';

  /// Convert a [Color] to RGB string e.g. rgb(255, 87, 51)
  static String toRGB(Color color) =>
      'rgb(${color.red}, ${color.green}, ${color.blue})';

  /// Convert a [Color] to HSL string e.g. hsl(14, 100%, 60%)
  static String toHSL(Color color) {
    final hsl = HSLColor.fromColor(color);
    return 'hsl(${hsl.hue.round()}, '
        '${(hsl.saturation * 100).round()}%, '
        '${(hsl.lightness * 100).round()}%)';
  }

  /// Convert a [Color] to CSS variable format e.g. --color-primary: #FF5733;
  static String toCSSVariable(Color color, {String name = 'color'}) =>
      '--$name: ${toHex(color)};';

  /// Returns true if the color is dark (luminance < 0.5)
  /// Use this to decide whether to show white or black text on top
  static bool isDark(Color color) => color.computeLuminance() < 0.5;

  /// Returns black or white depending on which has better contrast
  static Color contrastColor(Color background) =>
      isDark(background) ? Colors.white : Colors.black;

  /// Parse a hex string to a [Color]
  /// Accepts both #FF5733 and FF5733 formats
  static Color fromHex(String hex) {
    final cleaned = hex.replaceAll('#', '');
    return Color(int.parse('FF$cleaned', radix: 16));
  }
}
