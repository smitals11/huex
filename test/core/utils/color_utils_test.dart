import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:huex/core/utils/color_utils.dart';

void main() {
  group('ColorUtils', () {
    // ── toHex ──────────────────────────────────────
    group('toHex', () {
      test('returns uppercase hex with # prefix', () {
        expect(ColorUtils.toHex(const Color(0xFFFF5733)), '#FF5733');
      });

      test('returns correct hex for white', () {
        expect(ColorUtils.toHex(Colors.white), '#FFFFFF');
      });

      test('returns correct hex for black', () {
        expect(ColorUtils.toHex(Colors.black), '#000000');
      });
    });

    // ── toRGB ──────────────────────────────────────
    group('toRGB', () {
      test('returns correct RGB string', () {
        expect(
          ColorUtils.toRGB(const Color(0xFFFF5733)),
          'rgb(255, 87, 51)',
        );
      });

      test('returns correct RGB for white', () {
        expect(ColorUtils.toRGB(Colors.white), 'rgb(255, 255, 255)');
      });
    });

    // ── isDark ─────────────────────────────────────
    group('isDark', () {
      test('returns true for dark colors', () {
        expect(ColorUtils.isDark(Colors.black), isTrue);
        expect(ColorUtils.isDark(const Color(0xFF1A1A2E)), isTrue);
      });

      test('returns false for light colors', () {
        expect(ColorUtils.isDark(Colors.white), isFalse);
        expect(ColorUtils.isDark(const Color(0xFFFFF9C4)), isFalse);
      });
    });

    // ── contrastColor ──────────────────────────────
    group('contrastColor', () {
      test('returns white for dark backgrounds', () {
        expect(ColorUtils.contrastColor(Colors.black), Colors.white);
      });

      test('returns black for light backgrounds', () {
        expect(ColorUtils.contrastColor(Colors.white), Colors.black);
      });
    });

    // ── fromHex ────────────────────────────────────
    group('fromHex', () {
      test('parses hex with # prefix correctly', () {
        expect(ColorUtils.fromHex('#FF5733'), const Color(0xFFFF5733));
      });

      test('parses hex without # prefix correctly', () {
        expect(ColorUtils.fromHex('FF5733'), const Color(0xFFFF5733));
      });
    });
  });
}
