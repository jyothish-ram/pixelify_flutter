import 'dart:math';
import 'package:flutter/material.dart';

enum PixelPanelStyle { pixelOutline, glowingBorder, paperGrain, oldScreenCRT, grit }

class PixelPanel extends StatelessWidget {
  final Widget child;
  final double width;
  final double height;
  final PixelPanelStyle style;
  final double borderThickness;
  final double glowRadius;
  final bool showScanlines;
  final bool showPixelation;
  final Color borderColor;
  final List<Color>? gradientColors;

  /// Background color for the panel. When set to Colors.transparent,
  /// only the overlay effects (scanlines, noise) are shown without
  /// a solid background - useful for overlaying on images.
  final Color? backgroundColor;

  const PixelPanel({
    super.key,
    required this.child,
    this.width = 300,
    this.height = 200,
    this.style = PixelPanelStyle.pixelOutline,
    this.borderThickness = 4.0,
    this.glowRadius = 10.0,
    this.showScanlines = true,
    this.showPixelation = true,
    this.borderColor = Colors.white,
    this.gradientColors,
    this.backgroundColor,
  });

  Widget _buildBackground(BuildContext context) {
    switch (style) {
      case PixelPanelStyle.paperGrain:
        return Stack(
          children: [
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: gradientColors ??
                      [
                        Colors.grey.shade300,
                        Colors.grey.shade100,
                        Colors.grey.shade300,
                      ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            ),
            Positioned.fill(child: _NoiseOverlay(intensity: 0.1, pixelSize: 2)),
          ],
        );

      case PixelPanelStyle.oldScreenCRT:
        final isTransparent = backgroundColor == Colors.transparent;
        return Stack(
          children: [
            if (!isTransparent)
              Container(
                decoration: BoxDecoration(
                  color: backgroundColor,
                  gradient: backgroundColor == null
                      ? LinearGradient(
                          colors: gradientColors ??
                              [Colors.black87, Colors.black, Colors.black87],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        )
                      : null,
                ),
              ),
            Positioned.fill(
              child: _ScanlineOverlay(
                opacity: isTransparent ? 0.25 : 0.12,
                spacing: 3,
              ),
            ),
            if (showPixelation)
              Positioned.fill(
                  child: _NoiseOverlay(
                      intensity: isTransparent ? 0.08 : 0.06, pixelSize: 4)),
          ],
        );

      case PixelPanelStyle.grit:
        return Stack(
          children: [
            Container(
              color: backgroundColor ?? const Color(0xFF1A1C24),
            ),
            // Fine JPEG-like compression artifacts
            Positioned.fill(
              child: _GritOverlay(
                intensity: 0.03,
                pixelSize: 1,
                color: Colors.white,
                density: 0.08,
              ),
            ),
            Positioned.fill(
              child: _GritOverlay(
                intensity: 0.025,
                pixelSize: 1,
                color: Colors.black,
                density: 0.06,
              ),
            ),
            // Slightly larger scattered artifacts
            Positioned.fill(
              child: _GritOverlay(
                intensity: 0.02,
                pixelSize: 2,
                color: const Color(0xFF252830),
                density: 0.03,
              ),
            ),
          ],
        );

      case PixelPanelStyle.glowingBorder:
      case PixelPanelStyle.pixelOutline:
      default:
        return Container(
          color: backgroundColor ?? Colors.black,
        );
    }
  }

  BoxDecoration _buildBorder() {
    switch (style) {
      case PixelPanelStyle.pixelOutline:
        return BoxDecoration(
          border: Border.all(
            color: borderColor,
            width: borderThickness,
          ),
        );

      case PixelPanelStyle.glowingBorder:
        return BoxDecoration(
          border: Border.all(
            color: borderColor,
            width: borderThickness / 2,
          ),
          boxShadow: [
            BoxShadow(
              color: borderColor.withOpacity(0.9),
              blurRadius: glowRadius,
              spreadRadius: glowRadius / 2,
            )
          ],
        );

      default:
        return BoxDecoration();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: _buildBorder(),
      child: Stack(
        children: [
          _buildBackground(context),
          Padding(
            padding: EdgeInsets.all(borderThickness),
            child: child,
          ),
        ],
      ),
    );
  }
}

class _NoiseOverlay extends StatelessWidget {
  final double intensity;
  final double pixelSize;
  final int? seed;
  final Color noiseColor;

  const _NoiseOverlay({
    Key? key,
    required this.intensity,
    required this.pixelSize,
    this.seed,
    this.noiseColor = Colors.white,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _NoisePainter(
        intensity: intensity,
        pixelSize: pixelSize,
        seed: seed,
        noiseColor: noiseColor,
      ),
    );
  }
}

class _NoisePainter extends CustomPainter {
  final double intensity;
  final double pixelSize;
  final int? seed;
  final Color noiseColor;
  late final Random _random;

  _NoisePainter({
    required this.intensity,
    required this.pixelSize,
    this.seed,
    this.noiseColor = Colors.white,
  }) : _random = Random(seed);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = noiseColor.withOpacity(intensity)
      ..style = PaintingStyle.fill;

    for (double y = 0; y < size.height; y += pixelSize) {
      for (double x = 0; x < size.width; x += pixelSize) {
        if (_random.nextBool()) {
          canvas.drawRect(Rect.fromLTWH(x, y, pixelSize, pixelSize), paint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _NoisePainter oldDelegate) =>
      oldDelegate.seed != seed ||
      oldDelegate.intensity != intensity ||
      oldDelegate.pixelSize != pixelSize;
}

class _ScanlineOverlay extends StatelessWidget {
  final double opacity;
  final double spacing;
  final double offset;

  const _ScanlineOverlay({
    Key? key,
    this.opacity = 0.1,
    this.spacing = 4.0,
    this.offset = 0.0,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _ScanlinePainter(
        opacity: opacity,
        spacing: spacing,
        offset: offset,
      ),
    );
  }
}

class _ScanlinePainter extends CustomPainter {
  final double opacity;
  final double spacing;
  final double offset;

  _ScanlinePainter({
    required this.opacity,
    required this.spacing,
    this.offset = 0.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(opacity)
      ..strokeWidth = 1;

    for (double y = offset % spacing; y < size.height; y += spacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _ScanlinePainter oldDelegate) =>
      oldDelegate.offset != offset ||
      oldDelegate.opacity != opacity ||
      oldDelegate.spacing != spacing;
}

/// Grit overlay for creating subtle JPEG-like compression artifacts
class _GritOverlay extends StatelessWidget {
  final double intensity;
  final double pixelSize;
  final Color color;
  final double density;

  const _GritOverlay({
    Key? key,
    required this.intensity,
    required this.pixelSize,
    required this.color,
    this.density = 0.1,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _GritPainter(
        intensity: intensity,
        pixelSize: pixelSize,
        color: color,
        density: density,
      ),
    );
  }
}

class _GritPainter extends CustomPainter {
  final double intensity;
  final double pixelSize;
  final Color color;
  final double density;

  _GritPainter({
    required this.intensity,
    required this.pixelSize,
    required this.color,
    required this.density,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withOpacity(intensity)
      ..style = PaintingStyle.fill;

    // Create JPEG-like compression artifact pattern
    // Use prime numbers for better distribution
    final step = pixelSize.clamp(1.0, 4.0);

    for (double y = 0; y < size.height; y += step) {
      for (double x = 0; x < size.width; x += step) {
        // Hash function for pseudo-random but deterministic pattern
        final hash = ((x * 17 + y * 31 + (x * y * 0.1).toInt()) % 1000) / 1000.0;

        if (hash < density) {
          // Vary the opacity slightly for more natural look
          final opacityVar = 0.5 + (hash * 1.0);
          paint.color = color.withOpacity(intensity * opacityVar);

          canvas.drawRect(
            Rect.fromLTWH(x, y, pixelSize, pixelSize),
            paint,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _GritPainter oldDelegate) => false;
}


/// Animated CRT overlay widget that creates fuzzy TV static during transitions.
/// Use this for creating animated CRT effects on images or other content.
class AnimatedCRTOverlay extends StatefulWidget {
  /// Whether the CRT effect is visible
  final bool visible;

  /// Duration of the fade animation
  final Duration duration;

  /// Opacity when fully visible
  final double opacity;

  /// Scanline opacity
  final double scanlineOpacity;

  /// Scanline spacing
  final double scanlineSpacing;

  /// Noise intensity
  final double noiseIntensity;

  /// Noise pixel size
  final double noisePixelSize;

  /// Whether to animate the noise during transition
  final bool animateNoise;

  /// Animation speed for the noise (frames per second)
  final int noiseAnimationFps;

  /// Color of the noise effect (default white, use Colors.black for dark noise)
  final Color noiseColor;

  const AnimatedCRTOverlay({
    super.key,
    required this.visible,
    this.duration = const Duration(milliseconds: 400),
    this.opacity = 1.0,
    this.scanlineOpacity = 0.25,
    this.scanlineSpacing = 3.0,
    this.noiseIntensity = 0.08,
    this.noisePixelSize = 4.0,
    this.animateNoise = true,
    this.noiseAnimationFps = 15,
    this.noiseColor = Colors.white,
  });

  @override
  State<AnimatedCRTOverlay> createState() => _AnimatedCRTOverlayState();
}

class _AnimatedCRTOverlayState extends State<AnimatedCRTOverlay>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  int _noiseSeed = 0;
  double _scanlineOffset = 0.0;
  bool _isAnimatingNoise = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: widget.duration,
      vsync: this,
    );

    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    );

    _controller.addListener(_onAnimationTick);

    if (widget.visible) {
      _controller.value = 1.0;
    }
  }

  void _onAnimationTick() {
    if (_controller.isAnimating && widget.animateNoise) {
      if (!_isAnimatingNoise) {
        _isAnimatingNoise = true;
        _startNoiseAnimation();
      }
    } else {
      _isAnimatingNoise = false;
    }
  }

  void _startNoiseAnimation() {
    if (!_isAnimatingNoise || !mounted) return;

    final frameDuration = Duration(milliseconds: 1000 ~/ widget.noiseAnimationFps);

    Future.delayed(frameDuration, () {
      if (!mounted || !_isAnimatingNoise) return;
      setState(() {
        _noiseSeed = DateTime.now().microsecondsSinceEpoch;
        _scanlineOffset += 1.5;
      });
      _startNoiseAnimation();
    });
  }

  @override
  void didUpdateWidget(AnimatedCRTOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.visible != oldWidget.visible) {
      if (widget.visible) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    }
    if (widget.duration != oldWidget.duration) {
      _controller.duration = widget.duration;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _fadeAnimation,
      builder: (context, child) {
        if (_fadeAnimation.value == 0) return const SizedBox.shrink();

        // Increase noise intensity during transition for "fuzzy" effect
        final isTransitioning = _controller.isAnimating;
        final noiseMultiplier = isTransitioning ? 2.0 : 1.0;
        final scanlineMultiplier = isTransitioning ? 1.5 : 1.0;

        return Opacity(
          opacity: _fadeAnimation.value * widget.opacity,
          child: Stack(
            children: [
              // Scanlines with animated offset
              Positioned.fill(
                child: _ScanlineOverlay(
                  opacity: widget.scanlineOpacity * scanlineMultiplier,
                  spacing: widget.scanlineSpacing,
                  offset: _scanlineOffset,
                ),
              ),
              // Noise with animated seed
              Positioned.fill(
                child: _NoiseOverlay(
                  intensity: widget.noiseIntensity * noiseMultiplier,
                  pixelSize: widget.noisePixelSize,
                  seed: _noiseSeed,
                  noiseColor: widget.noiseColor,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// usage

// PixelPanel(
//   width: 320,
//   height: 180,
//   style: PixelPanelStyle.oldScreenCRT,
//   borderThickness: 5,
//   glowRadius: 15,
//   borderColor: Colors.greenAccent,
//   child: Center(
//     child: Text(
//       ' retro pixel panel ',
//       style: TextStyle(
//         color: Colors.greenAccent,
//         fontFamily: 'PressStart2P',
//         fontSize: 16,
//       ),
//     ),
//   ),
// );
