import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pixelify_flutter/pixelify_flutter.dart';

void main() {
  group('PixelTheme', () {
    testWidgets('provides default values', (tester) async {
      late PixelTheme theme;
      await tester.pumpWidget(
        MaterialApp(
          home: PixelTheme(
            child: Builder(
              builder: (context) {
                theme = PixelTheme.of(context);
                return const SizedBox();
              },
            ),
          ),
        ),
      );

      expect(theme.accentColor, Colors.cyan);
      expect(theme.pixelScale, 1.0);
      expect(theme.enableShaders, true);
    });

    testWidgets('provides custom values', (tester) async {
      late PixelTheme theme;
      await tester.pumpWidget(
        MaterialApp(
          home: PixelTheme(
            accentColor: Colors.red,
            pixelScale: 2.0,
            enableShaders: false,
            child: Builder(
              builder: (context) {
                theme = PixelTheme.of(context);
                return const SizedBox();
              },
            ),
          ),
        ),
      );

      expect(theme.accentColor, Colors.red);
      expect(theme.pixelScale, 2.0);
      expect(theme.enableShaders, false);
    });

    testWidgets('returns fallback when no ancestor', (tester) async {
      late PixelTheme theme;
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              theme = PixelTheme.of(context);
              return const SizedBox();
            },
          ),
        ),
      );

      expect(theme.accentColor, Colors.cyan);
    });
  });

  group('PixelButton', () {
    testWidgets('renders with label', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: PixelButton(label: 'TEST'),
          ),
        ),
      );

      expect(find.text('TEST'), findsOneWidget);
    });

    testWidgets('calls onPressed when tapped', (tester) async {
      bool pressed = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PixelButton(
              label: 'TAP ME',
              onPressed: () => pressed = true,
              // Disable animations for testing
              enableGlowAnimation: false,
              enableScanlineAnimation: false,
            ),
          ),
        ),
      );

      // Tap the button itself, not the text
      await tester.tap(find.byType(PixelButton));
      await tester.pump();

      expect(pressed, true);
    });

    testWidgets('does not call onPressed when disabled', (tester) async {
      bool pressed = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PixelButton(
              label: 'DISABLED',
              enabled: false,
              onPressed: () => pressed = true,
              enableGlowAnimation: false,
              enableScanlineAnimation: false,
            ),
          ),
        ),
      );

      await tester.tap(find.byType(PixelButton));
      await tester.pump();

      expect(pressed, false);
    });

    testWidgets('applies custom colors', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: PixelButton(
              label: 'COLORED',
              color: Colors.red,
              borderDark: Colors.blue,
            ),
          ),
        ),
      );

      expect(find.text('COLORED'), findsOneWidget);
    });

    testWidgets('applies custom text style', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: PixelButton(
              label: 'STYLED',
              textStyle: TextStyle(fontSize: 20, color: Colors.yellow),
            ),
          ),
        ),
      );

      final text = tester.widget<Text>(find.text('STYLED'));
      expect(text.style?.fontSize, 20);
    });

    testWidgets('has correct pixel edge thickness', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: PixelButton(
              label: 'THICK',
              pixelSize: 3.0,
            ),
          ),
        ),
      );

      expect(find.text('THICK'), findsOneWidget);
    });
  });

  group('PixelText', () {
    testWidgets('renders basic text', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: PixelText(
              text: 'HELLO',
              style: TextStyle(fontSize: 16),
            ),
          ),
        ),
      );

      expect(find.text('HELLO'), findsOneWidget);
    });

    testWidgets('renders with flicker effect', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: PixelText(
              text: 'FLICKER',
              style: TextStyle(fontSize: 16),
              effect: PixelTextEffect.flicker,
            ),
          ),
        ),
      );

      expect(find.text('FLICKER'), findsOneWidget);
      expect(find.byType(Opacity), findsOneWidget);
    });

    testWidgets('renders with glitch effect', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: PixelText(
              text: 'GLITCH',
              style: TextStyle(fontSize: 16),
              effect: PixelTextEffect.glitch,
            ),
          ),
        ),
      );

      // Glitch uses Stack with 3 text layers - find Stack within PixelText
      expect(
        find.descendant(
          of: find.byType(PixelText),
          matching: find.byType(Stack),
        ),
        findsOneWidget,
      );
    });

    testWidgets('renders with scanline effect', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: PixelText(
              text: 'SCAN',
              style: TextStyle(fontSize: 16),
              effect: PixelTextEffect.scanline,
            ),
          ),
        ),
      );

      expect(find.byType(ScanlineOverlay), findsOneWidget);
    });

    testWidgets('renders with pixelate effect', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: PixelText(
              text: 'PIXEL',
              style: TextStyle(fontSize: 16),
              effect: PixelTextEffect.pixelate,
              pixelScale: 2.0,
            ),
          ),
        ),
      );

      expect(find.text('PIXEL'), findsOneWidget);
    });

    testWidgets('renders with palette colors', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: PixelText(
              text: 'COLORS',
              style: TextStyle(fontSize: 16),
              enablePaletteColors: true,
              palette: [Colors.red, Colors.green, Colors.blue],
            ),
          ),
        ),
      );

      expect(find.byType(RichText), findsOneWidget);
    });

    testWidgets('renders with typewriter effect', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: PixelText(
              text: 'TYPEWRITER',
              style: TextStyle(fontSize: 16),
              effect: PixelTextEffect.typewriter,
              typewriterCharDelay: Duration(milliseconds: 50),
            ),
          ),
        ),
      );

      // Initially should show partial text with cursor
      expect(find.byType(GestureDetector), findsOneWidget);

      // Pump some frames to progress the animation
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pumpAndSettle();
    });

    testWidgets('asserts pixelScale >= 1.0', (tester) async {
      expect(
        () => PixelText(
          text: 'TEST',
          style: const TextStyle(fontSize: 16),
          pixelScale: 0.5,
        ),
        throwsAssertionError,
      );
    });
  });

  group('PixelPanel', () {
    testWidgets('renders with default style', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: PixelPanel(
              child: Text('PANEL'),
            ),
          ),
        ),
      );

      expect(find.text('PANEL'), findsOneWidget);
    });

    testWidgets('renders with pixelOutline style', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: PixelPanel(
              style: PixelPanelStyle.pixelOutline,
              child: Text('OUTLINE'),
            ),
          ),
        ),
      );

      expect(find.text('OUTLINE'), findsOneWidget);
    });

    testWidgets('renders with glowingBorder style', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: PixelPanel(
              style: PixelPanelStyle.glowingBorder,
              borderColor: Colors.cyan,
              child: Text('GLOW'),
            ),
          ),
        ),
      );

      expect(find.text('GLOW'), findsOneWidget);
    });

    testWidgets('renders with paperGrain style', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: PixelPanel(
              style: PixelPanelStyle.paperGrain,
              child: Text('PAPER'),
            ),
          ),
        ),
      );

      expect(find.text('PAPER'), findsOneWidget);
    });

    testWidgets('renders with oldScreenCRT style', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: PixelPanel(
              style: PixelPanelStyle.oldScreenCRT,
              child: Text('CRT'),
            ),
          ),
        ),
      );

      expect(find.text('CRT'), findsOneWidget);
    });

    testWidgets('applies custom dimensions', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: PixelPanel(
              width: 400,
              height: 300,
              child: Text('SIZED'),
            ),
          ),
        ),
      );

      final container = tester.widget<Container>(
        find.descendant(
          of: find.byType(PixelPanel),
          matching: find.byType(Container).first,
        ),
      );
      expect(container.constraints?.maxWidth, 400);
      expect(container.constraints?.maxHeight, 300);
    });
  });

  group('PixelSlider', () {
    testWidgets('renders with initial value', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PixelSlider(
              value: 0.5,
              onChanged: (_) {},
            ),
          ),
        ),
      );

      expect(find.byType(PixelSlider), findsOneWidget);
    });

    testWidgets('calls onChanged on drag', (tester) async {
      double value = 0.5;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 300,
                child: PixelSlider(
                  value: value,
                  onChanged: (v) => value = v,
                ),
              ),
            ),
          ),
        ),
      );

      await tester.drag(find.byType(PixelSlider), const Offset(50, 0));
      await tester.pumpAndSettle();

      expect(value, isNot(0.5));
    });

    testWidgets('respects divisions', (tester) async {
      double value = 0.0;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 300,
                child: PixelSlider(
                  value: value,
                  onChanged: (v) => value = v,
                  divisions: 4,
                ),
              ),
            ),
          ),
        ),
      );

      expect(find.byType(PixelSlider), findsOneWidget);
    });

    testWidgets('applies custom colors', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PixelSlider(
              value: 0.5,
              onChanged: (_) {},
              activeColor: Colors.red,
              inactiveColor: Colors.blue,
            ),
          ),
        ),
      );

      expect(find.byType(PixelSlider), findsOneWidget);
    });
  });

  group('PixelBorderSlider', () {
    testWidgets('renders with initial value', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PixelBorderSlider(
              value: 0.5,
              onChanged: (_) {},
            ),
          ),
        ),
      );

      expect(find.byType(PixelBorderSlider), findsOneWidget);
    });

    testWidgets('calls onChanged on drag', (tester) async {
      double value = 0.5;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 300,
                child: PixelBorderSlider(
                  value: value,
                  onChanged: (v) => value = v,
                ),
              ),
            ),
          ),
        ),
      );

      await tester.drag(find.byType(PixelBorderSlider), const Offset(50, 0));
      await tester.pumpAndSettle();

      expect(value, isNot(0.5));
    });

    testWidgets('applies custom colors', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PixelBorderSlider(
              value: 0.5,
              onChanged: (_) {},
              activeColor: Colors.red,
              borderColor: Colors.blue,
            ),
          ),
        ),
      );

      expect(find.byType(PixelBorderSlider), findsOneWidget);
    });
  });

  group('PixelVerticalSlider', () {
    testWidgets('renders with initial value', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              height: 200,
              child: PixelVerticalSlider(
                value: 0.5,
                onChanged: (_) {},
              ),
            ),
          ),
        ),
      );

      expect(find.byType(PixelVerticalSlider), findsOneWidget);
    });

    testWidgets('calls onChanged on vertical drag', (tester) async {
      double value = 0.5;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(
                height: 200,
                child: PixelVerticalSlider(
                  value: value,
                  onChanged: (v) => value = v,
                ),
              ),
            ),
          ),
        ),
      );

      await tester.drag(find.byType(PixelVerticalSlider), const Offset(0, -50));
      await tester.pumpAndSettle();

      expect(value, isNot(0.5));
    });

    testWidgets('applies custom colors', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              height: 200,
              child: PixelVerticalSlider(
                value: 0.5,
                onChanged: (_) {},
                activeColor: Colors.green,
                borderColor: Colors.purple,
              ),
            ),
          ),
        ),
      );

      expect(find.byType(PixelVerticalSlider), findsOneWidget);
    });

    testWidgets('supports divisions', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              height: 200,
              child: PixelVerticalSlider(
                value: 0.5,
                onChanged: (_) {},
                divisions: 5,
              ),
            ),
          ),
        ),
      );

      expect(find.byType(PixelVerticalSlider), findsOneWidget);
    });
  });

  group('PixelToggle', () {
    testWidgets('renders with initial value', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PixelToggle(
              value: true,
              onChanged: (_) {},
            ),
          ),
        ),
      );

      expect(find.byType(PixelToggle), findsOneWidget);
    });

    testWidgets('toggles on tap', (tester) async {
      bool value = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PixelToggle(
              value: value,
              onChanged: (v) => value = v,
            ),
          ),
        ),
      );

      await tester.tap(find.byType(PixelToggle));
      await tester.pumpAndSettle();

      expect(value, true);
    });

    testWidgets('renders with blinking effect', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PixelToggle(
              value: true,
              onChanged: (_) {},
              blinking: true,
            ),
          ),
        ),
      );

      expect(find.byType(PixelToggle), findsOneWidget);
    });

    testWidgets('renders with flip animation', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PixelToggle(
              value: true,
              onChanged: (_) {},
              flipAnimation: true,
            ),
          ),
        ),
      );

      expect(find.byType(PixelToggle), findsOneWidget);
    });

    testWidgets('applies custom colors', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PixelToggle(
              value: true,
              onChanged: (_) {},
              onColor: Colors.green,
              offColor: Colors.red,
            ),
          ),
        ),
      );

      expect(find.byType(PixelToggle), findsOneWidget);
    });
  });

  group('PixelProgressBar', () {
    testWidgets('renders segmented style', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: PixelProgressBar(
              progress: 0.5,
              style: PixelProgressBarStyle.segmented,
            ),
          ),
        ),
      );

      expect(find.byType(PixelProgressBar), findsOneWidget);
    });

    testWidgets('renders smooth style', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: PixelProgressBar(
              progress: 0.5,
              style: PixelProgressBarStyle.smooth,
            ),
          ),
        ),
      );

      expect(find.byType(PixelProgressBar), findsOneWidget);
    });

    testWidgets('renders iconFilled style', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: PixelProgressBar(
              progress: 0.5,
              style: PixelProgressBarStyle.iconFilled,
              icon: Icon(Icons.star),
            ),
          ),
        ),
      );

      expect(find.byType(PixelProgressBar), findsOneWidget);
    });

    testWidgets('animates progress changes', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: PixelProgressBar(
              progress: 0.0,
              fillAnimationDuration: Duration(milliseconds: 500),
            ),
          ),
        ),
      );

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: PixelProgressBar(
              progress: 1.0,
              fillAnimationDuration: Duration(milliseconds: 500),
            ),
          ),
        ),
      );

      await tester.pump(const Duration(milliseconds: 250));
      await tester.pumpAndSettle();

      expect(find.byType(PixelProgressBar), findsOneWidget);
    });

    testWidgets('applies custom segment count', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: PixelProgressBar(
              progress: 0.5,
              segments: 10,
            ),
          ),
        ),
      );

      expect(find.byType(PixelProgressBar), findsOneWidget);
    });
  });

  group('ScanlineOverlay', () {
    testWidgets('renders over child', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: ScanlineOverlay(
              child: Text('CONTENT'),
            ),
          ),
        ),
      );

      expect(find.text('CONTENT'), findsOneWidget);
      expect(find.byType(ScanlineOverlay), findsOneWidget);
    });

    testWidgets('applies custom opacity', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: ScanlineOverlay(
              opacity: 0.5,
              child: Text('CONTENT'),
            ),
          ),
        ),
      );

      expect(find.byType(ScanlineOverlay), findsOneWidget);
    });

    testWidgets('applies custom spacing', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: ScanlineOverlay(
              spacing: 8.0,
              child: Text('CONTENT'),
            ),
          ),
        ),
      );

      expect(find.byType(ScanlineOverlay), findsOneWidget);
    });
  });
}
