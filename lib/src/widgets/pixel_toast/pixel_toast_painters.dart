import 'package:flutter/material.dart';

/// Painter for stepped pixel border with 3D bevel effect.
/// This is the classic retro game UI border style.
class PixelSteppedBorderPainter extends CustomPainter {
  final Color backgroundColor;
  final Color borderColor;
  final Color borderLight;
  final Color borderShadow;
  final double pixelSize;
  final Color? accentColor;
  final bool showAccentBar;

  PixelSteppedBorderPainter({
    required this.backgroundColor,
    required this.borderColor,
    required this.borderLight,
    required this.borderShadow,
    required this.pixelSize,
    this.accentColor,
    this.showAccentBar = true,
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

    // === BORDER 2: Inner border with 3D bevel ===
    drawHLine(p * 2, w - p * 2, p, borderLight);
    drawVLine(p, p * 2, h - p * 2, borderLight);
    drawHLine(p * 2, w - p * 2, h - p * 2, borderShadow);
    drawVLine(w - p * 2, p * 2, h - p * 2, borderShadow);

    // Inner corner pixels for bevel
    drawPixel(p, p, borderLight);
    drawPixel(w - p * 2, p, borderLight);
    drawPixel(p, h - p * 2, borderShadow);
    drawPixel(w - p * 2, h - p * 2, borderShadow);

    // === Background fill ===
    final bgPaint = Paint()..color = backgroundColor;
    canvas.drawRect(
      Rect.fromLTWH(p * 2, p * 2, w - p * 4, h - p * 4),
      bgPaint,
    );

    // === Accent bar on left side (optional) ===
    if (showAccentBar && accentColor != null) {
      drawVLine(p * 2, p * 2, h - p * 2, accentColor!);
      drawVLine(p * 3, p * 2, h - p * 2, accentColor!);
    }
  }

  @override
  bool shouldRepaint(covariant PixelSteppedBorderPainter oldDelegate) {
    return oldDelegate.backgroundColor != backgroundColor ||
        oldDelegate.borderColor != borderColor ||
        oldDelegate.borderLight != borderLight ||
        oldDelegate.borderShadow != borderShadow ||
        oldDelegate.pixelSize != pixelSize ||
        oldDelegate.accentColor != accentColor ||
        oldDelegate.showAccentBar != showAccentBar;
  }
}

/// Painter for pill-shaped toast with staircase corners.
class PixelPillBorderPainter extends CustomPainter {
  final Color backgroundColor;
  final Color borderColor;
  final Color shadowColor;
  final double pixelSize;
  final int steps;
  final bool showShadow;
  final Offset shadowOffset;
  final Color? accentColor;

  PixelPillBorderPainter({
    required this.backgroundColor,
    required this.borderColor,
    required this.shadowColor,
    required this.pixelSize,
    this.steps = 3,
    this.showShadow = true,
    this.shadowOffset = const Offset(2, 2),
    this.accentColor,
  });

  Path _buildSteppedPath(double w, double h, double p, double offsetX, double offsetY) {
    final path = Path();
    final int s = steps;

    path.moveTo(p * s + offsetX, offsetY);
    path.lineTo(w - p * s + offsetX, offsetY);

    // Top-right corner
    for (int i = 0; i < s; i++) {
      path.lineTo(w - p * (s - 1 - i) + offsetX, p * i + offsetY);
      path.lineTo(w - p * (s - 1 - i) + offsetX, p * (i + 1) + offsetY);
    }

    path.lineTo(w + offsetX, h - p * s + offsetY);

    // Bottom-right corner
    for (int i = 0; i < s; i++) {
      path.lineTo(w - p * i + offsetX, h - p * (s - 1 - i) + offsetY);
      path.lineTo(w - p * (i + 1) + offsetX, h - p * (s - 1 - i) + offsetY);
    }

    path.lineTo(p * s + offsetX, h + offsetY);

    // Bottom-left corner
    for (int i = 0; i < s; i++) {
      path.lineTo(p * (s - 1 - i) + offsetX, h - p * i + offsetY);
      path.lineTo(p * (s - 1 - i) + offsetX, h - p * (i + 1) + offsetY);
    }

    path.lineTo(offsetX, p * s + offsetY);

    // Top-left corner
    for (int i = 0; i < s; i++) {
      path.lineTo(p * i + offsetX, p * (s - 1 - i) + offsetY);
      path.lineTo(p * (i + 1) + offsetX, p * (s - 1 - i) + offsetY);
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

    // Draw accent bar on left if provided
    if (accentColor != null) {
      final accentPath = Path();
      accentPath.addRect(Rect.fromLTWH(p * steps, p * 2, p * 2, h - p * 4));
      canvas.drawPath(accentPath, Paint()..color = accentColor!);
    }
  }

  @override
  bool shouldRepaint(covariant PixelPillBorderPainter oldDelegate) {
    return oldDelegate.backgroundColor != backgroundColor ||
        oldDelegate.borderColor != borderColor ||
        oldDelegate.shadowColor != shadowColor ||
        oldDelegate.pixelSize != pixelSize ||
        oldDelegate.steps != steps ||
        oldDelegate.showShadow != showShadow ||
        oldDelegate.shadowOffset != shadowOffset ||
        oldDelegate.accentColor != accentColor;
  }
}

/// Painter for inset/recessed toast with pressed-in 3D bevel.
class PixelInsetBorderPainter extends CustomPainter {
  final Color backgroundColor;
  final Color borderColor;
  final Color highlightColor;
  final Color shadowColor;
  final double pixelSize;
  final Color? accentColor;

  PixelInsetBorderPainter({
    required this.backgroundColor,
    required this.borderColor,
    required this.highlightColor,
    required this.shadowColor,
    required this.pixelSize,
    this.accentColor,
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
    drawHLine(p * 2, w - p * 2, p, shadowColor);
    drawVLine(p, p * 2, h - p * 2, shadowColor);
    drawHLine(p * 2, w - p * 2, h - p * 2, highlightColor);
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

    // === Accent bar on left side (optional) ===
    if (accentColor != null) {
      drawVLine(p * 2, p * 2, h - p * 2, accentColor!);
      drawVLine(p * 3, p * 2, h - p * 2, accentColor!);
    }
  }

  @override
  bool shouldRepaint(covariant PixelInsetBorderPainter oldDelegate) {
    return oldDelegate.backgroundColor != backgroundColor ||
        oldDelegate.borderColor != borderColor ||
        oldDelegate.highlightColor != highlightColor ||
        oldDelegate.shadowColor != shadowColor ||
        oldDelegate.pixelSize != pixelSize ||
        oldDelegate.accentColor != accentColor;
  }
}

/// Painter for filled style toast (solid background with type color).
class PixelFilledBorderPainter extends CustomPainter {
  final Color fillColor;
  final Color borderColor;
  final double pixelSize;

  PixelFilledBorderPainter({
    required this.fillColor,
    required this.borderColor,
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

    // === Border with stepped corners ===
    drawHLine(p * 2, w - p * 2, 0, borderColor);
    drawHLine(p * 2, w - p * 2, h - p, borderColor);
    drawVLine(0, p * 2, h - p * 2, borderColor);
    drawVLine(w - p, p * 2, h - p * 2, borderColor);

    // Corner pixels
    drawPixel(p, p, borderColor);
    drawPixel(w - p * 2, p, borderColor);
    drawPixel(p, h - p * 2, borderColor);
    drawPixel(w - p * 2, h - p * 2, borderColor);

    // === Background fill (including edge pixels) ===
    final bgPaint = Paint()..color = fillColor;
    // Main fill
    canvas.drawRect(
      Rect.fromLTWH(p, p * 2, w - p * 2, h - p * 4),
      bgPaint,
    );
    // Top and bottom fills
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
  bool shouldRepaint(covariant PixelFilledBorderPainter oldDelegate) {
    return oldDelegate.fillColor != fillColor ||
        oldDelegate.borderColor != borderColor ||
        oldDelegate.pixelSize != pixelSize;
  }
}

/// Painter for minimal style toast (just stepped border, no 3D effect).
class PixelMinimalBorderPainter extends CustomPainter {
  final Color backgroundColor;
  final Color borderColor;
  final double pixelSize;
  final Color? accentColor;

  PixelMinimalBorderPainter({
    required this.backgroundColor,
    required this.borderColor,
    required this.pixelSize,
    this.accentColor,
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

    // === Border with stepped corners ===
    drawHLine(p * 2, w - p * 2, 0, borderColor);
    drawHLine(p * 2, w - p * 2, h - p, borderColor);
    drawVLine(0, p * 2, h - p * 2, borderColor);
    drawVLine(w - p, p * 2, h - p * 2, borderColor);

    // Corner pixels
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

    // === Accent bar on left side (optional) ===
    if (accentColor != null) {
      drawVLine(p, p * 2, h - p * 2, accentColor!);
      drawVLine(p * 2, p * 2, h - p * 2, accentColor!);
    }
  }

  @override
  bool shouldRepaint(covariant PixelMinimalBorderPainter oldDelegate) {
    return oldDelegate.backgroundColor != backgroundColor ||
        oldDelegate.borderColor != borderColor ||
        oldDelegate.pixelSize != pixelSize ||
        oldDelegate.accentColor != accentColor;
  }
}

/// Simple scanline painter for CRT overlay effect on toasts.
class PixelToastScanlinePainter extends CustomPainter {
  final double opacity;
  final double spacing;

  PixelToastScanlinePainter({
    this.opacity = 0.1,
    this.spacing = 2.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.black.withValues(alpha: opacity)
      ..strokeWidth = 1;

    for (double y = 0; y < size.height; y += spacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant PixelToastScanlinePainter oldDelegate) {
    return oldDelegate.opacity != opacity || oldDelegate.spacing != spacing;
  }
}
