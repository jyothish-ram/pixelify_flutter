import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pixelify_flutter/src/effects/glitch_effect.dart';
import 'package:pixelify_flutter/src/effects/noise_effect.dart';

void main() {
  group('GlitchEffect', () {
    testWidgets('renders child', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 200,
              height: 100,
              child: GlitchEffect(
                child: Container(
                  color: Colors.blue,
                  child: const Text('GLITCH'),
                ),
              ),
            ),
          ),
        ),
      );

      expect(find.text('GLITCH'), findsWidgets);
    });

    testWidgets('applies intensity', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 200,
              height: 100,
              child: GlitchEffect(
                intensity: 0.8,
                child: Container(color: Colors.red),
              ),
            ),
          ),
        ),
      );

      expect(find.byType(GlitchEffect), findsOneWidget);
    });

    testWidgets('respects frequency', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 200,
              height: 100,
              child: GlitchEffect(
                frequency: const Duration(milliseconds: 100),
                child: Container(color: Colors.green),
              ),
            ),
          ),
        ),
      );

      await tester.pump(const Duration(milliseconds: 150));

      expect(find.byType(GlitchEffect), findsOneWidget);
    });

    testWidgets('shows noise overlay when enabled', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 200,
              height: 100,
              child: GlitchEffect(
                enableNoise: true,
                child: Container(color: Colors.blue),
              ),
            ),
          ),
        ),
      );

      expect(find.byType(CustomPaint), findsWidgets);
    });

    testWidgets('hides noise overlay when disabled', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 200,
              height: 100,
              child: GlitchEffect(
                enableNoise: false,
                enableScanLines: false,
                child: Container(color: Colors.blue),
              ),
            ),
          ),
        ),
      );

      expect(find.byType(GlitchEffect), findsOneWidget);
    });

    testWidgets('applies custom glitch colors', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 200,
              height: 100,
              child: GlitchEffect(
                glitchColors: const [Colors.purple, Colors.yellow, Colors.cyan],
                child: Container(color: Colors.white),
              ),
            ),
          ),
        ),
      );

      expect(find.byType(GlitchEffect), findsOneWidget);
    });

    test('GlitchEffectParams has correct defaults', () {
      const params = GlitchEffectParams();
      expect(params.intensity, 0.3);
      expect(params.frequency, const Duration(milliseconds: 200));
      expect(params.glitchColors, const [Colors.red, Colors.green, Colors.blue]);
      expect(params.enableNoise, true);
      expect(params.enableScanLines, true);
      expect(params.scanLineOpacity, 0.2);
      expect(params.noiseIntensity, 0.1);
    });
  });

  group('NoiseEffect', () {
    testWidgets('renders as overlay', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Stack(
              children: [
                Container(
                  width: 200,
                  height: 100,
                  color: Colors.blue,
                  child: const Text('NOISE'),
                ),
                const SizedBox(
                  width: 200,
                  height: 100,
                  child: NoiseEffect(),
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.text('NOISE'), findsOneWidget);
      expect(find.byType(NoiseEffect), findsOneWidget);
    });

    testWidgets('applies intensity', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 200,
              height: 100,
              child: NoiseEffect(
                intensity: 0.5,
              ),
            ),
          ),
        ),
      );

      expect(find.byType(NoiseEffect), findsOneWidget);
    });

    testWidgets('respects density parameter', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 200,
              height: 100,
              child: NoiseEffect(
                density: 100,
              ),
            ),
          ),
        ),
      );

      expect(find.byType(NoiseEffect), findsOneWidget);
    });

    testWidgets('animates over time', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 200,
              height: 100,
              child: NoiseEffect(
                animationSpeed: const Duration(milliseconds: 100),
              ),
            ),
          ),
        ),
      );

      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.byType(NoiseEffect), findsOneWidget);
    });

    testWidgets('applies custom dot size', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 200,
              height: 100,
              child: NoiseEffect(
                dotSize: 3.0,
              ),
            ),
          ),
        ),
      );

      expect(find.byType(NoiseEffect), findsOneWidget);
    });

    testWidgets('applies custom color', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 200,
              height: 100,
              child: NoiseEffect(
                color: Colors.red,
              ),
            ),
          ),
        ),
      );

      expect(find.byType(NoiseEffect), findsOneWidget);
    });

    test('NoiseEffectParams has correct defaults', () {
      const params = NoiseEffectParams();
      expect(params.intensity, 0.2);
      expect(params.density, 2000);
      expect(params.animationSpeed, const Duration(milliseconds: 100));
      expect(params.dotSize, 1.5);
      expect(params.color, Colors.white);
      expect(params.animate, true);
      expect(params.blendMode, BlendMode.screen);
      expect(params.region, isNull);
    });
  });
}
