import 'package:flutter/material.dart';
import '../core/pixel_theme.dart';

/// Button shape style
enum PixelButtonStyle {
  /// Rectangular button with stepped corners (default)
  rectangular,
  /// Rounded pill button with multi-stepped pixelated corners
  pill,
}

/// PixelButton with authentic retro stepped-corner border
/// Two borders: outer dark, inner with 3D bevel effect
class PixelButton extends StatefulWidget {
  final VoidCallback? onPressed;
  final bool enabled;
  final String label;
  final TextStyle? textStyle;

  final Color color;
  final Color hoverColor;
  final Color pressedColor;
  final Color disabledColor;

  // Border colors
  final Color borderDark;    // Outer edge color
  final double pixelSize;    // Size of each "pixel" in the border

  final bool enableGlowAnimation;
  final Color? glowColor;
  final bool enableScanlineAnimation;

  /// Use stepped corners with corner pixels (true) or smooth edges (false)
  final bool useSteppedCorners;

  /// Button style: rectangular (default) or pill (rounded)
  final PixelButtonStyle style;

  /// Number of corner steps for pill style (default 4)
  final int cornerSteps;

  const PixelButton({
    Key? key,
    required this.label,
    this.onPressed,
    this.enabled = true,
    this.textStyle,
    this.color = const Color(0xFF4A4D5E),
    this.hoverColor = const Color(0xFF6A6D7E),
    this.pressedColor = const Color(0xFF2A2D3E),
    this.disabledColor = const Color(0xFF555555),
    this.borderDark = const Color(0xFF000000),
    this.pixelSize = 2.0,
    this.enableGlowAnimation = false,
    this.glowColor,
    this.enableScanlineAnimation = false,
    this.useSteppedCorners = true,
    this.style = PixelButtonStyle.rectangular,
    this.cornerSteps = 4,
  }) : super(key: key);

  @override
  State<PixelButton> createState() => _PixelButtonState();
}

class _PixelButtonState extends State<PixelButton> with SingleTickerProviderStateMixin {
  bool _hovering = false;
  bool _pressed = false;

  AnimationController? _glowController;
  Animation<double>? _glowAnimation;

  Color get _backgroundColor {
    if (!widget.enabled) return widget.disabledColor;
    if (_pressed) return widget.pressedColor;
    if (_hovering) return widget.hoverColor;
    return widget.color;
  }

  Color get _borderLight {
    // Lighter than background for top-left inner edge
    final hsl = HSLColor.fromColor(_backgroundColor);
    return hsl.withLightness((hsl.lightness + 0.2).clamp(0.0, 1.0)).toColor();
  }

  Color get _borderShadow {
    // Darker than background for bottom-right inner edge
    final hsl = HSLColor.fromColor(_backgroundColor);
    return hsl.withLightness((hsl.lightness - 0.2).clamp(0.0, 1.0)).toColor();
  }

  @override
  void initState() {
    super.initState();
    if (widget.enableGlowAnimation) {
      _glowController = AnimationController(
        duration: const Duration(milliseconds: 1500),
        vsync: this,
      )..repeat(reverse: true);
      _glowAnimation = Tween<double>(begin: 0.3, end: 1.0).animate(
        CurvedAnimation(parent: _glowController!, curve: Curves.easeInOut),
      );
    }
  }

  @override
  void dispose() {
    _glowController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Use provided textStyle, or fall back to theme, or use defaults
    final theme = PixelTheme.maybeOf(context);
    final textStyle = widget.textStyle ??
        theme?.textStyle(fontSize: 10) ??
        const TextStyle(
          fontFamily: 'PressStart2P',
          fontSize: 10,
          color: Colors.white,
        );

    Widget buttonContent;

    if (widget.style == PixelButtonStyle.pill) {
      // Pill style with multi-stepped rounded corners
      buttonContent = CustomPaint(
        painter: _PixelPillPainter(
          backgroundColor: _backgroundColor,
          borderColor: widget.borderDark,
          pixelSize: widget.pixelSize,
          steps: widget.cornerSteps,
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: widget.pixelSize * (widget.cornerSteps + 2) + 16,
            vertical: widget.pixelSize * 3 + 8,
          ),
          child: Text(widget.label, style: textStyle),
        ),
      );
    } else {
      // Rectangular style (default)
      buttonContent = CustomPaint(
        painter: _PixelBorderPainter(
          backgroundColor: _backgroundColor,
          borderDark: widget.borderDark,
          borderLight: _borderLight,
          borderShadow: _borderShadow,
          pixelSize: widget.pixelSize,
          useSteppedCorners: widget.useSteppedCorners,
        ),
        child: Padding(
          padding: EdgeInsets.all(widget.pixelSize * 3 + 8),
          child: Text(widget.label, style: textStyle),
        ),
      );
    }

    // Add scanlines if enabled
    if (widget.enableScanlineAnimation) {
      buttonContent = Stack(
        children: [
          buttonContent,
          Positioned.fill(
            child: ClipRRect(
              child: CustomPaint(
                painter: _ScanlinePainter(),
              ),
            ),
          ),
        ],
      );
    }

    // Add glow if enabled
    if (widget.enableGlowAnimation && _glowAnimation != null) {
      final glowColor = widget.glowColor ?? widget.borderDark;
      buttonContent = AnimatedBuilder(
        animation: _glowAnimation!,
        builder: (context, child) {
          return Container(
            decoration: BoxDecoration(
              boxShadow: [
                BoxShadow(
                  color: glowColor.withOpacity(_glowAnimation!.value * 0.6),
                  blurRadius: 12 * _glowAnimation!.value,
                  spreadRadius: 2 * _glowAnimation!.value,
                ),
              ],
            ),
            child: child,
          );
        },
        child: buttonContent,
      );
    }

    return MouseRegion(
      cursor: widget.enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
      onEnter: (_) => setState(() => _hovering = true),
      onExit: (_) => setState(() => _hovering = false),
      child: GestureDetector(
        onTapDown: widget.enabled ? (_) => setState(() => _pressed = true) : null,
        onTapUp: widget.enabled
            ? (_) {
                setState(() => _pressed = false);
                widget.onPressed?.call();
              }
            : null,
        onTapCancel: () => setState(() => _pressed = false),
        child: buttonContent,
      ),
    );
  }
}

/// Draws pixel-perfect stepped corner borders - 2 borders only
class _PixelBorderPainter extends CustomPainter {
  final Color backgroundColor;
  final Color borderDark;
  final Color borderLight;
  final Color borderShadow;
  final double pixelSize;
  final bool useSteppedCorners;

  _PixelBorderPainter({
    required this.backgroundColor,
    required this.borderDark,
    required this.borderLight,
    required this.borderShadow,
    required this.pixelSize,
    this.useSteppedCorners = true,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final double p = pixelSize;
    final double w = size.width;
    final double h = size.height;

    void drawPixel(double x, double y, Color color) {
      canvas.drawRect(
        Rect.fromLTWH(x, y, p, p),
        Paint()..color = color,
      );
    }

    void drawHLine(double x1, double x2, double y, Color color) {
      canvas.drawRect(
        Rect.fromLTWH(x1, y, x2 - x1, p),
        Paint()..color = color,
      );
    }

    void drawVLine(double x, double y1, double y2, Color color) {
      canvas.drawRect(
        Rect.fromLTWH(x, y1, p, y2 - y1),
        Paint()..color = color,
      );
    }

    if (useSteppedCorners) {
      // === BORDER 1: Outer border with stepped corners ===
      // Top edge (with corner cutouts)
      drawHLine(p * 2, w - p * 2, 0, borderDark);
      // Bottom edge
      drawHLine(p * 2, w - p * 2, h - p, borderDark);
      // Left edge
      drawVLine(0, p * 2, h - p * 2, borderDark);
      // Right edge
      drawVLine(w - p, p * 2, h - p * 2, borderDark);

      // Corner pixels for stepped effect
      drawPixel(p, p, borderDark);
      drawPixel(w - p * 2, p, borderDark);
      drawPixel(p, h - p * 2, borderDark);
      drawPixel(w - p * 2, h - p * 2, borderDark);
    } else {
      // === BORDER 1: Outer border without stepped corners (smooth) ===
      drawHLine(p, w - p, 0, borderDark);
      drawHLine(p, w - p, h - p, borderDark);
      drawVLine(0, p, h - p, borderDark);
      drawVLine(w - p, p, h - p, borderDark);
    }

    // === BORDER 2: Inner border with 3D bevel ===
    // Top edge (light - highlight)
    drawHLine(p * 2, w - p * 2, p, borderLight);
    // Left edge (light - highlight)
    drawVLine(p, p * 2, h - p * 2, borderLight);
    // Bottom edge (shadow)
    drawHLine(p * 2, w - p * 2, h - p * 2, borderShadow);
    // Right edge (shadow)
    drawVLine(w - p * 2, p * 2, h - p * 2, borderShadow);

    // Inner corner pixels for bevel
    drawPixel(p, p, borderLight);  // top-left
    drawPixel(w - p * 2, p, borderLight);  // top-right (light side)
    drawPixel(p, h - p * 2, borderShadow);  // bottom-left (shadow side)
    drawPixel(w - p * 2, h - p * 2, borderShadow);  // bottom-right

    // === Background fill ===
    final bgPaint = Paint()..color = backgroundColor;
    canvas.drawRect(
      Rect.fromLTWH(p * 2, p * 2, w - p * 4, h - p * 4),
      bgPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _PixelBorderPainter oldDelegate) {
    return oldDelegate.backgroundColor != backgroundColor ||
        oldDelegate.borderDark != borderDark ||
        oldDelegate.borderLight != borderLight ||
        oldDelegate.useSteppedCorners != useSteppedCorners ||
        oldDelegate.borderShadow != borderShadow ||
        oldDelegate.pixelSize != pixelSize;
  }
}

/// Scanline overlay painter
class _ScanlinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.black.withOpacity(0.15)
      ..strokeWidth = 1;

    for (double y = 0; y < size.height; y += 3) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Draws pixel-perfect pill/rounded button with multi-stepped corners
class _PixelPillPainter extends CustomPainter {
  final Color backgroundColor;
  final Color borderColor;
  final double pixelSize;
  final int steps;

  _PixelPillPainter({
    required this.backgroundColor,
    required this.borderColor,
    required this.pixelSize,
    this.steps = 4,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final double p = pixelSize;
    final double w = size.width;
    final double h = size.height;

    // Build stepped pill path
    final path = Path();

    // Start at top-left after the stepped corner area
    path.moveTo(p * steps, 0);

    // Top edge
    path.lineTo(w - p * steps, 0);

    // Top-right corner - staircase down (horizontal then vertical for each step)
    for (int i = 0; i < steps; i++) {
      path.lineTo(w - p * (steps - 1 - i), p * i);
      path.lineTo(w - p * (steps - 1 - i), p * (i + 1));
    }

    // Right edge
    path.lineTo(w, h - p * steps);

    // Bottom-right corner - staircase (horizontal then vertical for each step)
    for (int i = 0; i < steps; i++) {
      path.lineTo(w - p * i, h - p * (steps - 1 - i));
      path.lineTo(w - p * (i + 1), h - p * (steps - 1 - i));
    }

    // Bottom edge
    path.lineTo(p * steps, h);

    // Bottom-left corner - staircase up (horizontal then vertical for each step)
    for (int i = 0; i < steps; i++) {
      path.lineTo(p * (steps - 1 - i), h - p * i);
      path.lineTo(p * (steps - 1 - i), h - p * (i + 1));
    }

    // Left edge
    path.lineTo(0, p * steps);

    // Top-left corner - staircase (horizontal then vertical for each step)
    for (int i = 0; i < steps; i++) {
      path.lineTo(p * i, p * (steps - 1 - i));
      path.lineTo(p * (i + 1), p * (steps - 1 - i));
    }

    path.close();

    // Fill background
    canvas.drawPath(path, Paint()..color = backgroundColor);

    // Draw border
    canvas.drawPath(
      path,
      Paint()
        ..color = borderColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = p,
    );
  }

  @override
  bool shouldRepaint(covariant _PixelPillPainter oldDelegate) {
    return oldDelegate.backgroundColor != backgroundColor ||
        oldDelegate.borderColor != borderColor ||
        oldDelegate.pixelSize != pixelSize ||
        oldDelegate.steps != steps;
  }
}
