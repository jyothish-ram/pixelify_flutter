import 'package:flutter/material.dart';

/// A panel widget with optional pixel-art stepped corners for retro game UIs.
///
/// [PixelSteppedPanel] renders a container with pixel-perfect stepped corners
/// that give a classic 8-bit/16-bit aesthetic. It can toggle between stepped
/// pixel-art corners and smooth rounded corners via [useSteppedCorners].
///
/// {@tool snippet}
/// Basic usage:
/// ```dart
/// PixelSteppedPanel(
///   useSteppedCorners: true,
///   backgroundColor: Color(0xFF2A2D3A),
///   borderColor: Color(0xFF4A4E65),
///   child: Text('GAME PANEL'),
/// )
/// ```
/// {@end-tool}
///
/// See also:
/// * [PixelPillPanel], for pill-shaped panels with multi-step staircase corners
/// * [PixelInsetPanel], for inset panels with 3D bevel effect
class PixelSteppedPanel extends StatelessWidget {
  /// The widget to display inside the panel.
  final Widget child;

  /// Padding around the [child] widget.
  final EdgeInsets padding;

  /// Background color of the panel interior.
  final Color backgroundColor;

  /// Color of the panel border.
  final Color borderColor;

  /// Color of the drop shadow. Defaults to [borderColor] with 50% opacity.
  final Color? shadowColor;

  /// Size of each pixel unit for the stepped corners.
  final double pixelSize;

  /// Whether to use stepped pixel-art corners (true) or smooth rounded corners (false).
  final bool useSteppedCorners;

  /// Border radius when [useSteppedCorners] is false.
  final double borderRadius;

  /// Border width when [useSteppedCorners] is false.
  final double borderWidth;

  /// Whether to show a drop shadow behind the panel.
  final bool showShadow;

  /// Offset of the drop shadow.
  final Offset shadowOffset;

  /// Creates a pixel-art stepped panel.
  const PixelSteppedPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(12),
    this.backgroundColor = const Color(0xFF2A2D3A),
    this.borderColor = const Color(0xFF4A4E65),
    this.shadowColor,
    this.pixelSize = 2.0,
    this.useSteppedCorners = true,
    this.borderRadius = 8.0,
    this.borderWidth = 2.0,
    this.showShadow = true,
    this.shadowOffset = const Offset(3, 3),
  });

  @override
  Widget build(BuildContext context) {
    if (useSteppedCorners) {
      return CustomPaint(
        painter: _SteppedPanelPainter(
          backgroundColor: backgroundColor,
          borderColor: borderColor,
          shadowColor: shadowColor ?? borderColor.withValues(alpha: 0.5),
          pixelSize: pixelSize,
          showShadow: showShadow,
          shadowOffset: shadowOffset,
        ),
        child: Padding(
          padding: padding.add(EdgeInsets.all(pixelSize * 2)),
          child: child,
        ),
      );
    }

    // Smooth rounded corners fallback
    return Container(
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: borderColor, width: borderWidth),
        boxShadow: showShadow
            ? [
                BoxShadow(
                  color: shadowColor ?? borderColor.withValues(alpha: 0.5),
                  offset: shadowOffset,
                  blurRadius: 0,
                ),
              ]
            : null,
      ),
      child: Padding(
        padding: padding,
        child: child,
      ),
    );
  }
}

/// Painter for pixel-perfect stepped corner panels
class _SteppedPanelPainter extends CustomPainter {
  final Color backgroundColor;
  final Color borderColor;
  final Color shadowColor;
  final double pixelSize;
  final bool showShadow;
  final Offset shadowOffset;

  _SteppedPanelPainter({
    required this.backgroundColor,
    required this.borderColor,
    required this.shadowColor,
    required this.pixelSize,
    required this.showShadow,
    required this.shadowOffset,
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

    // Draw shadow first (offset)
    if (showShadow) {
      final sx = shadowOffset.dx;
      final sy = shadowOffset.dy;

      // Shadow - same shape but offset
      // Top edge (with corner cutouts)
      drawHLine(p * 2 + sx, w - p * 2 + sx, sy, shadowColor);
      // Bottom edge
      drawHLine(p * 2 + sx, w - p * 2 + sx, h - p + sy, shadowColor);
      // Left edge
      drawVLine(sx, p * 2 + sy, h - p * 2 + sy, shadowColor);
      // Right edge
      drawVLine(w - p + sx, p * 2 + sy, h - p * 2 + sy, shadowColor);

      // Shadow corner pixels
      drawPixel(p + sx, p + sy, shadowColor);
      drawPixel(w - p * 2 + sx, p + sy, shadowColor);
      drawPixel(p + sx, h - p * 2 + sy, shadowColor);
      drawPixel(w - p * 2 + sx, h - p * 2 + sy, shadowColor);

      // Fill shadow interior
      final shadowPaint = Paint()..color = shadowColor;
      canvas.drawRect(
        Rect.fromLTWH(p * 2 + sx, p * 2 + sy, w - p * 4, h - p * 4),
        shadowPaint,
      );
    }

    // === BORDER: Outer border with stepped corners ===
    // Top edge (with corner cutouts)
    drawHLine(p * 2, w - p * 2, 0, borderColor);
    // Bottom edge
    drawHLine(p * 2, w - p * 2, h - p, borderColor);
    // Left edge
    drawVLine(0, p * 2, h - p * 2, borderColor);
    // Right edge
    drawVLine(w - p, p * 2, h - p * 2, borderColor);

    // Corner pixels for stepped effect
    drawPixel(p, p, borderColor);
    drawPixel(w - p * 2, p, borderColor);
    drawPixel(p, h - p * 2, borderColor);
    drawPixel(w - p * 2, h - p * 2, borderColor);

    // === Background fill ===
    final bgPaint = Paint()..color = backgroundColor;
    canvas.drawRect(
      Rect.fromLTWH(p, p * 2, w - p * 2, h - p * 4),
      bgPaint,
    );
    canvas.drawRect(
      Rect.fromLTWH(p * 2, p, w - p * 4, p),
      bgPaint,
    );
    canvas.drawRect(
      Rect.fromLTWH(p * 2, h - p * 2, w - p * 4, p),
      bgPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _SteppedPanelPainter oldDelegate) {
    return oldDelegate.backgroundColor != backgroundColor ||
        oldDelegate.borderColor != borderColor ||
        oldDelegate.shadowColor != shadowColor ||
        oldDelegate.pixelSize != pixelSize ||
        oldDelegate.showShadow != showShadow ||
        oldDelegate.shadowOffset != shadowOffset;
  }
}

/// A pill-shaped panel with multi-stepped staircase corners for retro game UIs.
///
/// [PixelPillPanel] creates a horizontally elongated panel with stepped
/// staircase corners on all four sides, giving a more rounded pixel-art look.
/// The number of steps in each corner is controlled by [cornerSteps].
///
/// {@tool snippet}
/// Basic usage:
/// ```dart
/// PixelPillPanel(
///   useSteppedCorners: true,
///   cornerSteps: 4,
///   child: Text('SELECT YOUR RESPONSE'),
/// )
/// ```
/// {@end-tool}
///
/// See also:
/// * [PixelSteppedPanel], for basic panels with simple stepped corners
/// * [PixelInsetPanel], for inset panels with 3D bevel effect
class PixelPillPanel extends StatelessWidget {
  /// The widget to display inside the panel.
  final Widget child;

  /// Padding around the [child] widget.
  final EdgeInsets padding;

  /// Background color of the panel interior.
  final Color backgroundColor;

  /// Color of the panel border.
  final Color borderColor;

  /// Color of the drop shadow. Defaults to [borderColor] with 50% opacity.
  final Color? shadowColor;

  /// Size of each pixel unit for the stepped corners.
  final double pixelSize;

  /// Number of staircase steps in each corner. Higher values create rounder corners.
  final int cornerSteps;

  /// Whether to use stepped pixel-art corners (true) or smooth rounded corners (false).
  final bool useSteppedCorners;

  /// Border radius when [useSteppedCorners] is false.
  final double borderRadius;

  /// Whether to show a drop shadow behind the panel.
  final bool showShadow;

  /// Offset of the drop shadow.
  final Offset shadowOffset;

  /// Creates a pill-shaped pixel-art panel.
  const PixelPillPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    this.backgroundColor = const Color(0xFF2A2D3A),
    this.borderColor = const Color(0xFF4A4E65),
    this.shadowColor,
    this.pixelSize = 2.0,
    this.cornerSteps = 4,
    this.useSteppedCorners = true,
    this.borderRadius = 20.0,
    this.showShadow = true,
    this.shadowOffset = const Offset(2, 2),
  });

  @override
  Widget build(BuildContext context) {
    if (useSteppedCorners) {
      return CustomPaint(
        painter: _PillPanelPainter(
          backgroundColor: backgroundColor,
          borderColor: borderColor,
          shadowColor: shadowColor ?? borderColor.withValues(alpha: 0.5),
          pixelSize: pixelSize,
          steps: cornerSteps,
          showShadow: showShadow,
          shadowOffset: shadowOffset,
        ),
        child: Padding(
          padding: padding.add(EdgeInsets.symmetric(
            horizontal: pixelSize * (cornerSteps + 1),
            vertical: pixelSize * 2,
          )),
          child: child,
        ),
      );
    }

    // Smooth rounded corners fallback
    return Container(
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: borderColor, width: pixelSize),
        boxShadow: showShadow
            ? [
                BoxShadow(
                  color: shadowColor ?? borderColor.withValues(alpha: 0.5),
                  offset: shadowOffset,
                  blurRadius: 0,
                ),
              ]
            : null,
      ),
      child: Padding(
        padding: padding,
        child: child,
      ),
    );
  }
}

/// Painter for pill-shaped panels with stepped corners
class _PillPanelPainter extends CustomPainter {
  final Color backgroundColor;
  final Color borderColor;
  final Color shadowColor;
  final double pixelSize;
  final int steps;
  final bool showShadow;
  final Offset shadowOffset;

  _PillPanelPainter({
    required this.backgroundColor,
    required this.borderColor,
    required this.shadowColor,
    required this.pixelSize,
    required this.steps,
    required this.showShadow,
    required this.shadowOffset,
  });

  Path _buildSteppedPath(double w, double h, double p, double offsetX, double offsetY) {
    final path = Path();

    // Start at top-left after the stepped corner area
    path.moveTo(p * steps + offsetX, offsetY);

    // Top edge
    path.lineTo(w - p * steps + offsetX, offsetY);

    // Top-right corner - staircase down
    for (int i = 0; i < steps; i++) {
      path.lineTo(w - p * (steps - 1 - i) + offsetX, p * i + offsetY);
      path.lineTo(w - p * (steps - 1 - i) + offsetX, p * (i + 1) + offsetY);
    }

    // Right edge
    path.lineTo(w + offsetX, h - p * steps + offsetY);

    // Bottom-right corner - staircase
    for (int i = 0; i < steps; i++) {
      path.lineTo(w - p * i + offsetX, h - p * (steps - 1 - i) + offsetY);
      path.lineTo(w - p * (i + 1) + offsetX, h - p * (steps - 1 - i) + offsetY);
    }

    // Bottom edge
    path.lineTo(p * steps + offsetX, h + offsetY);

    // Bottom-left corner - staircase up
    for (int i = 0; i < steps; i++) {
      path.lineTo(p * (steps - 1 - i) + offsetX, h - p * i + offsetY);
      path.lineTo(p * (steps - 1 - i) + offsetX, h - p * (i + 1) + offsetY);
    }

    // Left edge
    path.lineTo(offsetX, p * steps + offsetY);

    // Top-left corner - staircase
    for (int i = 0; i < steps; i++) {
      path.lineTo(p * i + offsetX, p * (steps - 1 - i) + offsetY);
      path.lineTo(p * (i + 1) + offsetX, p * (steps - 1 - i) + offsetY);
    }

    path.close();
    return path;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final double p = pixelSize;
    final double w = size.width;
    final double h = size.height;

    // Draw shadow first
    if (showShadow) {
      final shadowPath = _buildSteppedPath(w, h, p, shadowOffset.dx, shadowOffset.dy);
      canvas.drawPath(shadowPath, Paint()..color = shadowColor);
    }

    // Build main path
    final path = _buildSteppedPath(w, h, p, 0, 0);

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
  bool shouldRepaint(covariant _PillPanelPainter oldDelegate) {
    return oldDelegate.backgroundColor != backgroundColor ||
        oldDelegate.borderColor != borderColor ||
        oldDelegate.shadowColor != shadowColor ||
        oldDelegate.pixelSize != pixelSize ||
        oldDelegate.steps != steps ||
        oldDelegate.showShadow != showShadow ||
        oldDelegate.shadowOffset != shadowOffset;
  }
}

/// An inset panel with beveled 3D effect for a "pressed in" appearance.
///
/// [PixelInsetPanel] creates a recessed panel with inner shadows that give
/// the appearance of being pressed into the surface. The top-left edges are
/// darker (shadow) and bottom-right edges are lighter (highlight), creating
/// a classic inset bevel effect common in retro game UIs.
///
/// {@tool snippet}
/// Basic usage:
/// ```dart
/// PixelInsetPanel(
///   useSteppedCorners: true,
///   child: Column(
///     children: [
///       Text('STATISTICS'),
///       Text('Health: 100%'),
///     ],
///   ),
/// )
/// ```
/// {@end-tool}
///
/// See also:
/// * [PixelSteppedPanel], for basic panels with simple stepped corners
/// * [PixelPillPanel], for pill-shaped panels with multi-step staircase corners
class PixelInsetPanel extends StatelessWidget {
  /// The widget to display inside the panel.
  final Widget child;

  /// Padding around the [child] widget.
  final EdgeInsets padding;

  /// Background color of the panel interior.
  final Color backgroundColor;

  /// Color of the panel border.
  final Color borderColor;

  /// Color for the highlight edge (bottom-right). Auto-calculated if null.
  final Color? highlightColor;

  /// Color for the shadow edge (top-left). Auto-calculated if null.
  final Color? shadowColor;

  /// Size of each pixel unit for the stepped corners.
  final double pixelSize;

  /// Whether to use stepped pixel-art corners (true) or smooth rounded corners (false).
  final bool useSteppedCorners;

  /// Border radius when [useSteppedCorners] is false.
  final double borderRadius;

  /// Creates an inset pixel-art panel with 3D bevel effect.
  const PixelInsetPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(12),
    this.backgroundColor = const Color(0xFF1A1C24),
    this.borderColor = const Color(0xFF3D4155),
    this.highlightColor,
    this.shadowColor,
    this.pixelSize = 2.0,
    this.useSteppedCorners = true,
    this.borderRadius = 8.0,
  });

  @override
  Widget build(BuildContext context) {
    final highlight = highlightColor ??
        HSLColor.fromColor(backgroundColor)
            .withLightness((HSLColor.fromColor(backgroundColor).lightness + 0.15).clamp(0.0, 1.0))
            .toColor();
    final shadow = shadowColor ??
        HSLColor.fromColor(backgroundColor)
            .withLightness((HSLColor.fromColor(backgroundColor).lightness - 0.1).clamp(0.0, 1.0))
            .toColor();

    if (useSteppedCorners) {
      return CustomPaint(
        painter: _InsetPanelPainter(
          backgroundColor: backgroundColor,
          borderColor: borderColor,
          highlightColor: highlight,
          shadowColor: shadow,
          pixelSize: pixelSize,
        ),
        child: Padding(
          padding: padding.add(EdgeInsets.all(pixelSize * 2)),
          child: child,
        ),
      );
    }

    // Smooth rounded corners fallback with inset shadow effect
    return Container(
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: borderColor, width: pixelSize),
        boxShadow: [
          BoxShadow(
            color: shadow,
            offset: const Offset(2, 2),
            blurRadius: 0,
            spreadRadius: -1,
          ),
          BoxShadow(
            color: highlight,
            offset: const Offset(-1, -1),
            blurRadius: 0,
            spreadRadius: -1,
          ),
        ],
      ),
      child: Padding(
        padding: padding,
        child: child,
      ),
    );
  }
}

/// Painter for inset panels with 3D bevel effect
class _InsetPanelPainter extends CustomPainter {
  final Color backgroundColor;
  final Color borderColor;
  final Color highlightColor;
  final Color shadowColor;
  final double pixelSize;

  _InsetPanelPainter({
    required this.backgroundColor,
    required this.borderColor,
    required this.highlightColor,
    required this.shadowColor,
    required this.pixelSize,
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

    // === BORDER 1: Outer border with stepped corners ===
    drawHLine(p * 2, w - p * 2, 0, borderColor);
    drawHLine(p * 2, w - p * 2, h - p, borderColor);
    drawVLine(0, p * 2, h - p * 2, borderColor);
    drawVLine(w - p, p * 2, h - p * 2, borderColor);

    // Corner pixels for stepped effect
    drawPixel(p, p, borderColor);
    drawPixel(w - p * 2, p, borderColor);
    drawPixel(p, h - p * 2, borderColor);
    drawPixel(w - p * 2, h - p * 2, borderColor);

    // === BORDER 2: Inner border with inverted 3D bevel (inset) ===
    // Top edge (shadow - darker for inset)
    drawHLine(p * 2, w - p * 2, p, shadowColor);
    // Left edge (shadow - darker for inset)
    drawVLine(p, p * 2, h - p * 2, shadowColor);
    // Bottom edge (highlight for inset)
    drawHLine(p * 2, w - p * 2, h - p * 2, highlightColor);
    // Right edge (highlight for inset)
    drawVLine(w - p * 2, p * 2, h - p * 2, highlightColor);

    // Inner corner pixels for bevel
    drawPixel(p, p, shadowColor);
    drawPixel(w - p * 2, p, shadowColor);
    drawPixel(p, h - p * 2, highlightColor);
    drawPixel(w - p * 2, h - p * 2, highlightColor);

    // === Background fill ===
    final bgPaint = Paint()..color = backgroundColor;
    canvas.drawRect(
      Rect.fromLTWH(p * 2, p * 2, w - p * 4, h - p * 4),
      bgPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _InsetPanelPainter oldDelegate) {
    return oldDelegate.backgroundColor != backgroundColor ||
        oldDelegate.borderColor != borderColor ||
        oldDelegate.highlightColor != highlightColor ||
        oldDelegate.shadowColor != shadowColor ||
        oldDelegate.pixelSize != pixelSize;
  }
}
