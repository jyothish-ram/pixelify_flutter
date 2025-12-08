import 'package:flutter/material.dart';

/// PixelButton with authentic retro stepped-corner border
/// Replicates classic game UI button style with pixel-perfect edges
class PixelButton extends StatefulWidget {
  final VoidCallback? onPressed;
  final bool enabled;
  final String label;
  final TextStyle? textStyle;

  final Color color;
  final Color hoverColor;
  final Color pressedColor;
  final Color disabledColor;

  // Border colors for 3D effect (outer to inner)
  final Color borderDark;    // Darkest outer edge
  final Color borderMid;     // Middle border
  final Color borderLight;   // Inner highlight

  final double pixelSize;    // Size of each "pixel" in the border

  final bool enableGlowAnimation;
  final bool enableScanlineAnimation;

  const PixelButton({
    Key? key,
    required this.label,
    this.onPressed,
    this.enabled = true,
    this.textStyle,
    this.color = const Color(0xFF4A4D5E),
    this.hoverColor = const Color(0xFF6A6D7E),      // Noticeably lighter on hover
    this.pressedColor = const Color(0xFF2A2D3E),    // Darker when pressed
    this.disabledColor = const Color(0xFF555555),
    this.borderDark = const Color(0xFF000000),      // Pure black outer edge
    this.borderMid = const Color(0xFF1A1C24),       // Very dark middle
    this.borderLight = const Color(0xFF8A8D9E),     // Light inner highlight
    this.pixelSize = 2.0,
    this.enableGlowAnimation = false,
    this.enableScanlineAnimation = false,
  }) : super(key: key);

  @override
  State<PixelButton> createState() => _PixelButtonState();
}

class _PixelButtonState extends State<PixelButton> {
  bool _hovering = false;
  bool _pressed = false;

  Color get _backgroundColor {
    if (!widget.enabled) return widget.disabledColor;
    if (_pressed) return widget.pressedColor;
    if (_hovering) return widget.hoverColor;
    return widget.color;
  }

  @override
  Widget build(BuildContext context) {
    final textStyle = widget.textStyle ??
        const TextStyle(
          fontFamily: 'PressStart2P',
          fontSize: 10,
          color: Colors.white,
        );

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
        child: CustomPaint(
          painter: _PixelBorderPainter(
            backgroundColor: _backgroundColor,
            borderDark: widget.borderDark,
            borderMid: widget.borderMid,
            borderLight: widget.borderLight,
            pixelSize: widget.pixelSize,
          ),
          child: Padding(
            padding: EdgeInsets.all(widget.pixelSize * 4 + 8),
            child: Text(widget.label, style: textStyle),
          ),
        ),
      ),
    );
  }
}

/// Draws pixel-perfect stepped corner borders
class _PixelBorderPainter extends CustomPainter {
  final Color backgroundColor;
  final Color borderDark;
  final Color borderMid;
  final Color borderLight;
  final double pixelSize;

  _PixelBorderPainter({
    required this.backgroundColor,
    required this.borderDark,
    required this.borderMid,
    required this.borderLight,
    required this.pixelSize,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final double p = pixelSize; // Pixel unit size
    final double w = size.width;
    final double h = size.height;

    // Helper to draw a pixel
    void drawPixel(double x, double y, Color color) {
      canvas.drawRect(
        Rect.fromLTWH(x, y, p, p),
        Paint()..color = color,
      );
    }

    // Helper to draw horizontal line of pixels
    void drawHLine(double x1, double x2, double y, Color color) {
      canvas.drawRect(
        Rect.fromLTWH(x1, y, x2 - x1, p),
        Paint()..color = color,
      );
    }

    // Helper to draw vertical line of pixels
    void drawVLine(double x, double y1, double y2, Color color) {
      canvas.drawRect(
        Rect.fromLTWH(x, y1, p, y2 - y1),
        Paint()..color = color,
      );
    }

    // === LAYER 1: Outermost dark border ===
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

    // === LAYER 2: Middle border ===
    // Top edge
    drawHLine(p * 3, w - p * 3, p, borderMid);
    // Bottom edge
    drawHLine(p * 3, w - p * 3, h - p * 2, borderMid);
    // Left edge
    drawVLine(p, p * 3, h - p * 3, borderMid);
    // Right edge
    drawVLine(w - p * 2, p * 3, h - p * 3, borderMid);

    // Corner pixels
    drawPixel(p * 2, p * 2, borderMid);
    drawPixel(w - p * 3, p * 2, borderMid);
    drawPixel(p * 2, h - p * 3, borderMid);
    drawPixel(w - p * 3, h - p * 3, borderMid);

    // === LAYER 3: Inner highlight border ===
    // Top edge
    drawHLine(p * 4, w - p * 4, p * 2, borderLight);
    // Left edge
    drawVLine(p * 2, p * 4, h - p * 4, borderLight);

    // Corner pixels
    drawPixel(p * 3, p * 3, borderLight);

    // === LAYER 4: Background fill ===
    final bgPaint = Paint()..color = backgroundColor;

    // Main body (inside the borders)
    canvas.drawRect(
      Rect.fromLTWH(p * 3, p * 3, w - p * 6, h - p * 6),
      bgPaint,
    );

    // Fill corner areas
    canvas.drawRect(Rect.fromLTWH(p * 4, p * 2, w - p * 8, p), bgPaint);
    canvas.drawRect(Rect.fromLTWH(p * 2, p * 4, p, h - p * 8), bgPaint);
  }

  @override
  bool shouldRepaint(covariant _PixelBorderPainter oldDelegate) {
    return oldDelegate.backgroundColor != backgroundColor ||
        oldDelegate.borderDark != borderDark ||
        oldDelegate.borderMid != borderMid ||
        oldDelegate.borderLight != borderLight ||
        oldDelegate.pixelSize != pixelSize;
  }
}
