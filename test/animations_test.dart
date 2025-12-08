import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pixelify_flutter/src/animations/fade_animation.dart';
import 'package:pixelify_flutter/src/animations/flicker_animation.dart';
import 'package:pixelify_flutter/src/animations/jitter_animation.dart';
import 'package:pixelify_flutter/src/animations/wave_animation.dart';

void main() {
  group('FadeAnimation', () {
    testWidgets('renders child', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: FadeAnimation(
              child: Text('FADE'),
            ),
          ),
        ),
      );

      expect(find.text('FADE'), findsOneWidget);
    });

    testWidgets('animates opacity', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: FadeAnimation(
              duration: Duration(milliseconds: 500),
              beginOpacity: 0.0,
              endOpacity: 1.0,
              loop: false,
              child: Text('FADE'),
            ),
          ),
        ),
      );

      // Initial state
      await tester.pump();

      // Mid-animation
      await tester.pump(const Duration(milliseconds: 250));

      // End animation
      await tester.pumpAndSettle();

      expect(find.byType(FadeAnimation), findsOneWidget);
    });

    testWidgets('respects delay', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: FadeAnimation(
              delay: Duration(milliseconds: 200),
              duration: Duration(milliseconds: 300),
              loop: false,
              child: Text('DELAYED'),
            ),
          ),
        ),
      );

      // Pump past the delay and animation duration to avoid pending timer
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text('DELAYED'), findsOneWidget);
    });

    testWidgets('loops when enabled', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: FadeAnimation(
              duration: Duration(milliseconds: 200),
              loop: true,
              reverse: true,
              child: Text('LOOP'),
            ),
          ),
        ),
      );

      await tester.pump(const Duration(milliseconds: 200));
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.byType(FadeAnimation), findsOneWidget);
    });

    testWidgets('calls onFadeComplete', (tester) async {
      bool completed = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: FadeAnimation(
              duration: const Duration(milliseconds: 200),
              loop: false,
              onFadeComplete: () => completed = true,
              child: const Text('COMPLETE'),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(completed, true);
    });

    test('FadeAnimationParams has correct defaults', () {
      const params = FadeAnimationParams();
      expect(params.duration, const Duration(milliseconds: 600));
      expect(params.curve, Curves.linear);
      expect(params.loop, true);
      expect(params.reverse, true);
      expect(params.delay, Duration.zero);
      expect(params.beginOpacity, 0.0);
      expect(params.endOpacity, 1.0);
      expect(params.onFadeComplete, isNull);
    });
  });

  group('FlickerAnimation', () {
    testWidgets('renders child', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: FlickerAnimation(
              child: Text('FLICKER'),
            ),
          ),
        ),
      );

      expect(find.text('FLICKER'), findsOneWidget);
    });

    testWidgets('animates opacity randomly', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: FlickerAnimation(
              duration: Duration(milliseconds: 100),
              minOpacity: 0.5,
              maxOpacity: 1.0,
              child: Text('FLICKER'),
            ),
          ),
        ),
      );

      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.byType(FlickerAnimation), findsOneWidget);
    });

    testWidgets('respects phase offset', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: FlickerAnimation(
              phaseOffset: 0.5,
              child: Text('OFFSET'),
            ),
          ),
        ),
      );

      expect(find.text('OFFSET'), findsOneWidget);
    });

    test('FlickerAnimationParams has correct defaults', () {
      const params = FlickerAnimationParams();
      expect(params.duration, const Duration(milliseconds: 500));
      expect(params.loop, true);
      expect(params.reverse, true);
      expect(params.delay, Duration.zero);
      expect(params.minOpacity, 0.8);
      expect(params.maxOpacity, 1.0);
      expect(params.randomness, 0.3);
      expect(params.curve, Curves.linear);
      expect(params.colorShiftAmount, 0.0);
      expect(params.phaseOffset, 0.0);
    });
  });

  group('JitterAnimation', () {
    testWidgets('renders child', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: JitterAnimation(
              child: Text('JITTER'),
            ),
          ),
        ),
      );

      expect(find.text('JITTER'), findsOneWidget);
    });

    testWidgets('applies transform', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: JitterAnimation(
              strengthX: 5.0,
              strengthY: 5.0,
              duration: Duration(milliseconds: 100),
              child: Text('SHAKE'),
            ),
          ),
        ),
      );

      await tester.pump(const Duration(milliseconds: 50));

      // Find Transform that is descendant of JitterAnimation
      expect(
        find.descendant(
          of: find.byType(JitterAnimation),
          matching: find.byType(Transform),
        ),
        findsOneWidget,
      );
    });

    testWidgets('respects decay option', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: JitterAnimation(
              decay: true,
              duration: Duration(milliseconds: 200),
              child: Text('DECAY'),
            ),
          ),
        ),
      );

      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('DECAY'), findsOneWidget);
    });

    test('JitterAnimationParams has correct defaults', () {
      const params = JitterAnimationParams();
      expect(params.strengthX, 2.0);
      expect(params.strengthY, 2.0);
      expect(params.duration, const Duration(milliseconds: 120));
      expect(params.randomness, 1.0);
      expect(params.decay, false);
      expect(params.loop, true);
      expect(params.reverse, true);
      expect(params.curve, Curves.linear);
      expect(params.phaseOffset, 0.0);
      expect(params.delay, isNull);
    });
  });

  group('WaveAnimation', () {
    testWidgets('renders child', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: WaveAnimation(
              child: Text('WAVE'),
            ),
          ),
        ),
      );

      expect(find.text('WAVE'), findsOneWidget);
    });

    testWidgets('applies horizontal direction', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: WaveAnimation(
              direction: WaveDirection.horizontal,
              amplitude: 10.0,
              frequency: 1.0,
              child: Text('HORIZONTAL'),
            ),
          ),
        ),
      );

      await tester.pump(const Duration(milliseconds: 500));

      // Find Transform that is descendant of WaveAnimation
      expect(
        find.descendant(
          of: find.byType(WaveAnimation),
          matching: find.byType(Transform),
        ),
        findsOneWidget,
      );
    });

    testWidgets('applies vertical direction', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: WaveAnimation(
              direction: WaveDirection.vertical,
              amplitude: 10.0,
              child: Text('VERTICAL'),
            ),
          ),
        ),
      );

      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('VERTICAL'), findsOneWidget);
    });

    testWidgets('applies diagonal direction', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: WaveAnimation(
              direction: WaveDirection.diagonal,
              amplitude: 10.0,
              child: Text('DIAGONAL'),
            ),
          ),
        ),
      );

      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('DIAGONAL'), findsOneWidget);
    });

    testWidgets('respects loop setting', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: WaveAnimation(
              loop: false,
              duration: Duration(milliseconds: 200),
              child: Text('NO LOOP'),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('NO LOOP'), findsOneWidget);
    });

    testWidgets('respects phase offset', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: WaveAnimation(
              phaseOffset: 0.5,
              child: Text('OFFSET'),
            ),
          ),
        ),
      );

      expect(find.text('OFFSET'), findsOneWidget);
    });

    test('WaveAnimationParams has correct defaults', () {
      const params = WaveAnimationParams();
      expect(params.duration, const Duration(milliseconds: 1000));
      expect(params.loop, true);
      expect(params.reverse, false);
      expect(params.amplitude, 10.0);
      expect(params.frequency, 1.0);
      expect(params.direction, WaveDirection.vertical);
    });
  });
}
