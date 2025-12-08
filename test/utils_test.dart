import 'dart:typed_data';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pixelify_flutter/src/utils/palette.dart';
import 'package:pixelify_flutter/src/utils/dithering.dart';

void main() {
  group('Palette', () {
    test('creates custom palette', () {
      final palette = Palette([Colors.red, Colors.green, Colors.blue]);
      expect(palette.colors.length, 3);
    });

    test('gameboy palette has 4 colors', () {
      expect(Palette.gameboy.colors.length, 4);
    });

    test('gameboy palette has correct colors', () {
      final colors = Palette.gameboy.colors;
      expect(colors[0], const Color(0xFF0F380F));
      expect(colors[1], const Color(0xFF306230));
      expect(colors[2], const Color(0xFF8BAC0F));
      expect(colors[3], const Color(0xFF9BBC0F));
    });

    test('nearest returns exact match', () {
      final palette = Palette([Colors.red, Colors.green, Colors.blue]);
      expect(palette.nearest(Colors.red), Colors.red);
      expect(palette.nearest(Colors.green), Colors.green);
      expect(palette.nearest(Colors.blue), Colors.blue);
    });

    test('nearest returns closest color', () {
      final palette = Palette([Colors.black, Colors.white]);

      // Dark gray should be closer to black
      final darkGray = Color(0xFF333333);
      expect(palette.nearest(darkGray), Colors.black);

      // Light gray should be closer to white
      final lightGray = Color(0xFFCCCCCC);
      expect(palette.nearest(lightGray), Colors.white);
    });

    test('nearest handles mid-range colors', () {
      final palette = Palette([
        const Color(0xFF000000), // black
        const Color(0xFFFF0000), // red
        const Color(0xFF00FF00), // green
        const Color(0xFF0000FF), // blue
      ]);

      // Orange should be closest to red
      final orange = Color(0xFFFF8800);
      expect(palette.nearest(orange), const Color(0xFFFF0000));

      // Cyan should be closest to green or blue
      final cyan = Color(0xFF00FFFF);
      final result = palette.nearest(cyan);
      expect(result == const Color(0xFF00FF00) || result == const Color(0xFF0000FF), true);
    });

    test('nearest with single color palette returns that color', () {
      final palette = Palette([Colors.purple]);
      expect(palette.nearest(Colors.red), Colors.purple);
      expect(palette.nearest(Colors.blue), Colors.purple);
      expect(palette.nearest(Colors.green), Colors.purple);
    });

    test('gameboy nearest finds closest retro color', () {
      final result = Palette.gameboy.nearest(const Color(0xFF00FF00));
      // Bright green should match one of the gameboy greens
      expect(Palette.gameboy.colors.contains(result), true);
    });
  });

  group('Dithering', () {
    test('floydSteinbergDither returns same size buffer', () {
      final width = 4;
      final height = 4;
      final rgba = Uint8List(width * height * 4);

      // Fill with gray
      for (int i = 0; i < rgba.length; i += 4) {
        rgba[i] = 128; // R
        rgba[i + 1] = 128; // G
        rgba[i + 2] = 128; // B
        rgba[i + 3] = 255; // A
      }

      final result = floydSteinbergDither(rgba, width, height, Palette.gameboy);

      expect(result.length, rgba.length);
    });

    test('floydSteinbergDither maps colors to palette', () {
      final width = 2;
      final height = 2;
      final rgba = Uint8List(width * height * 4);

      // Fill with a color not in the gameboy palette
      for (int i = 0; i < rgba.length; i += 4) {
        rgba[i] = 255; // R - bright red
        rgba[i + 1] = 0; // G
        rgba[i + 2] = 0; // B
        rgba[i + 3] = 255; // A
      }

      final result = floydSteinbergDither(rgba, width, height, Palette.gameboy);

      // Check that resulting colors are from the palette
      for (int i = 0; i < result.length; i += 4) {
        final color = Color.fromARGB(255, result[i], result[i + 1], result[i + 2]);
        expect(Palette.gameboy.colors.contains(color), true);
      }
    });

    test('floydSteinbergDither preserves alpha', () {
      final width = 2;
      final height = 2;
      final rgba = Uint8List(width * height * 4);

      // Fill with different alpha values
      for (int i = 0; i < rgba.length; i += 4) {
        rgba[i] = 100;
        rgba[i + 1] = 100;
        rgba[i + 2] = 100;
        rgba[i + 3] = 200; // Custom alpha
      }

      final result = floydSteinbergDither(rgba, width, height, Palette.gameboy);

      // Alpha should be preserved
      for (int i = 0; i < result.length; i += 4) {
        expect(result[i + 3], 200);
      }
    });

    test('floydSteinbergDither handles 1x1 image', () {
      final rgba = Uint8List(4);
      rgba[0] = 128;
      rgba[1] = 128;
      rgba[2] = 128;
      rgba[3] = 255;

      final result = floydSteinbergDither(rgba, 1, 1, Palette.gameboy);

      expect(result.length, 4);
      final color = Color.fromARGB(255, result[0], result[1], result[2]);
      expect(Palette.gameboy.colors.contains(color), true);
    });

    test('floydSteinbergDither handles all black image', () {
      final width = 4;
      final height = 4;
      final rgba = Uint8List(width * height * 4);

      // All black
      for (int i = 0; i < rgba.length; i += 4) {
        rgba[i] = 0;
        rgba[i + 1] = 0;
        rgba[i + 2] = 0;
        rgba[i + 3] = 255;
      }

      final result = floydSteinbergDither(rgba, width, height, Palette.gameboy);

      // Should map to darkest gameboy color
      final darkestColor = Palette.gameboy.colors.first;
      for (int i = 0; i < result.length; i += 4) {
        expect(result[i], darkestColor.red);
        expect(result[i + 1], darkestColor.green);
        expect(result[i + 2], darkestColor.blue);
      }
    });

    test('floydSteinbergDither handles all white image', () {
      final width = 4;
      final height = 4;
      final rgba = Uint8List(width * height * 4);

      // All white
      for (int i = 0; i < rgba.length; i += 4) {
        rgba[i] = 255;
        rgba[i + 1] = 255;
        rgba[i + 2] = 255;
        rgba[i + 3] = 255;
      }

      final result = floydSteinbergDither(rgba, width, height, Palette.gameboy);

      // Should map to lightest gameboy color
      final lightestColor = Palette.gameboy.colors.last;
      for (int i = 0; i < result.length; i += 4) {
        expect(result[i], lightestColor.red);
        expect(result[i + 1], lightestColor.green);
        expect(result[i + 2], lightestColor.blue);
      }
    });

    test('floydSteinbergDither handles gradient', () {
      final width = 8;
      final height = 1;
      final rgba = Uint8List(width * height * 4);

      // Create gradient from black to white
      for (int x = 0; x < width; x++) {
        final i = x * 4;
        final value = (x * 255 ~/ (width - 1));
        rgba[i] = value;
        rgba[i + 1] = value;
        rgba[i + 2] = value;
        rgba[i + 3] = 255;
      }

      final result = floydSteinbergDither(rgba, width, height, Palette.gameboy);

      // All resulting colors should be from the palette
      for (int i = 0; i < result.length; i += 4) {
        final color = Color.fromARGB(255, result[i], result[i + 1], result[i + 2]);
        expect(Palette.gameboy.colors.contains(color), true);
      }
    });
  });
}
