# CLAUDE.md - Pixelify Flutter

## Project Overview
Pixelify Flutter is a retro pixel-art UI component library for Flutter. It provides pixel-style widgets, animations, effects, and utilities for creating nostalgic gaming-inspired interfaces.

## Build & Test Commands
```bash
# Run all tests
flutter test

# Run specific test file
flutter test test/pixelify_flutter_test.dart

# Run tests with coverage
flutter test --coverage

# Build example app for macOS
cd example && flutter build macos

# Run example app
cd example && flutter run -d macos

# Analyze code
flutter analyze

# Format code
dart format lib test
```

## Project Structure
```
pixelify_flutter/
├── lib/
│   ├── pixelify_flutter.dart          # Main export file
│   └── src/
│       ├── widgets/                    # UI Components
│       │   ├── pixel_button.dart
│       │   ├── pixel_text.dart
│       │   ├── pixel_progress_bar.dart
│       │   ├── pixel_notification_card.dart
│       │   └── pixel_container.dart
│       ├── animations/                 # Animation widgets
│       │   ├── fade_animation.dart
│       │   ├── flicker_animation.dart
│       │   ├── jitter_animation.dart
│       │   └── wave_animation.dart
│       ├── effects/                    # Visual effects
│       │   ├── pixelate_effect.dart
│       │   ├── scanline_effect.dart
│       │   ├── bloom_effect.dart
│       │   ├── glitch_effect.dart
│       │   └── noise_effect.dart
│       └── utils/                      # Utilities
│           ├── pixel_palette.dart
│           ├── dithering.dart
│           ├── shader_loader.dart
│           └── pixel_theme.dart
├── shaders/                            # GLSL fragment shaders
│   ├── bloom.frag
│   ├── pixelate.frag
│   └── scanline.frag
├── test/                               # Test files
│   ├── pixelify_flutter_test.dart
│   ├── animations_test.dart
│   ├── effects_test.dart
│   └── utils_test.dart
└── example/                            # Example app
    └── lib/main.dart
```

## Testing Guidelines

### Widget Testing Best Practices

1. **Use specific finders** - Avoid `find.byType(Transform)` which may find multiple widgets from MaterialApp/Scaffold. Use descendant finders:
```dart
expect(
  find.descendant(
    of: find.byType(MyWidget),
    matching: find.byType(Transform),
  ),
  findsOneWidget,
);
```

2. **Handle infinite animations** - Widgets with continuous animations will cause `pumpAndSettle()` to timeout. Use `pump()` with specific duration instead:
```dart
// BAD - will timeout on infinite animations
await tester.pumpAndSettle();

// GOOD - pump specific duration
await tester.pump(const Duration(milliseconds: 100));
```

3. **Disable animations in tests** - For widgets with optional animations, disable them for reliable testing:
```dart
PixelButton(
  label: 'TEST',
  enableGlowAnimation: false,
  enableScanlineAnimation: false,
  onPressed: () {},
)
```

4. **Avoid pending timers** - If using `Future.delayed`, ensure tests pump past the delay duration to avoid "Timer is still pending" errors:
```dart
// Widget has 200ms delay
await tester.pump(const Duration(milliseconds: 300)); // Pump past delay
```

5. **Tap the widget, not the text** - For buttons with overlays, tap the widget type rather than text:
```dart
// May fail if text is obscured
await tester.tap(find.text('BUTTON'));

// More reliable
await tester.tap(find.byType(PixelButton));
```

### Animation Widget Patterns

When creating stateful animation widgets:

1. **Track disposal state** to prevent callbacks after dispose:
```dart
class _MyAnimationState extends State<MyAnimation> {
  bool _isDisposed = false;

  @override
  void initState() {
    super.initState();
    Future.delayed(widget.delay, () {
      if (!_isDisposed && mounted) {
        _controller.forward();
      }
    });
  }

  @override
  void dispose() {
    _isDisposed = true;
    _controller.dispose();
    super.dispose();
  }
}
```

2. **Initialize lists before use** - Don't use `late` for lists that might be accessed before initialization:
```dart
// BAD - can cause LateInitializationError
late List<Offset> _points;

// GOOD - initialize empty
List<Offset> _points = [];
```

3. **Check mounted in post-frame callbacks**:
```dart
WidgetsBinding.instance.addPostFrameCallback((_) {
  if (!mounted) return;
  // Safe to call setState
  setState(() { /* ... */ });
});
```

### Layout Debugging

For RenderFlex overflow errors:

1. **Account for borders** - Container borders reduce available inner space:
```dart
// If container has border width 1, inner width is totalWidth - 2
final double innerWidth = segments * (segmentWidth + margin);
final double totalWidth = innerWidth + 2; // +2 for border
```

2. **Use Clip.hardEdge** for Stack children that might overflow:
```dart
Stack(
  clipBehavior: Clip.hardEdge,
  children: [...],
)
```

## Key APIs

### PixelButton
```dart
PixelButton(
  label: 'CLICK',
  onPressed: () {},
  color: Colors.blue,
  outlineColor: Colors.black,
  pixelEdgeThickness: 3.0,
  enableGlowAnimation: true,
  enableScanlineAnimation: true,
)
```

### PixelProgressBar
```dart
PixelProgressBar(
  progress: 0.5,
  style: PixelProgressBarStyle.segmented, // segmented, smooth, iconFilled
  segments: 15,
  fillColor: Colors.cyanAccent,
  showScanlines: true,
  showGlow: true,
)
```

### GlitchEffect
```dart
GlitchEffect(
  intensity: 0.3,
  frequency: const Duration(milliseconds: 200),
  child: Text('GLITCH'),
)
```

### NoiseEffect
```dart
NoiseEffect(
  intensity: 0.2,
  density: 2000,
  animate: true,
  color: Colors.white,
)
```

## Shader Notes

Fragment shaders are in `/shaders/` directory. Key considerations:

1. **Array size must match initialization**: `float weights[5] = float[](...)`
2. **Use proper GLSL ES precision**: `precision highp float;`
3. **Shader loading is async** - handle loading states in widgets
