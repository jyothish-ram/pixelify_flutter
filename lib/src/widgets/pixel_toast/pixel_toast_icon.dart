import 'package:flutter/material.dart';
import 'pixel_toast_type.dart';

/// Pixel-style icon for toast notifications.
/// Uses CustomPaint to create pixel-perfect icons that match the retro aesthetic.
class PixelToastIcon extends StatelessWidget {
  /// The toast type determines the default icon.
  final PixelToastType type;

  /// Custom icon to override the default.
  final IconData? icon;

  /// Icon color.
  final Color? color;

  /// Size of the icon.
  final double size;

  /// Size of each pixel unit.
  final double pixelSize;

  /// Whether to use custom pixel-art icons or Material icons.
  final bool usePixelArt;

  const PixelToastIcon({
    super.key,
    required this.type,
    this.icon,
    this.color,
    this.size = 24.0,
    this.pixelSize = 2.0,
    this.usePixelArt = true,
  });

  @override
  Widget build(BuildContext context) {
    final iconColor = color ?? type.defaultColor;

    if (usePixelArt) {
      return SizedBox(
        width: size,
        height: size,
        child: CustomPaint(
          painter: _PixelIconPainter(
            type: type,
            color: iconColor,
            pixelSize: pixelSize,
          ),
        ),
      );
    }

    return Icon(
      icon ?? type.defaultIcon,
      color: iconColor,
      size: size,
    );
  }
}

/// Custom painter for pixel-art style icons.
class _PixelIconPainter extends CustomPainter {
  final PixelToastType type;
  final Color color;
  final double pixelSize;

  _PixelIconPainter({
    required this.type,
    required this.color,
    required this.pixelSize,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final double p = pixelSize;
    final paint = Paint()..color = color;

    // Center the icon
    final offsetX = (size.width - p * 8) / 2;
    final offsetY = (size.height - p * 8) / 2;

    void drawPixel(int x, int y) {
      canvas.drawRect(
        Rect.fromLTWH(offsetX + x * p, offsetY + y * p, p, p),
        paint,
      );
    }

    switch (type) {
      case PixelToastType.info:
        _drawInfoIcon(drawPixel);
        break;
      case PixelToastType.success:
        _drawSuccessIcon(drawPixel);
        break;
      case PixelToastType.warning:
        _drawWarningIcon(drawPixel);
        break;
      case PixelToastType.error:
        _drawErrorIcon(drawPixel);
        break;
      case PixelToastType.custom:
        _drawInfoIcon(drawPixel);
        break;
    }
  }

  /// 8x8 pixel "i" info icon.
  void _drawInfoIcon(void Function(int x, int y) drawPixel) {
    // Circle outline
    for (int x = 2; x <= 5; x++) {
      drawPixel(x, 0); // top
      drawPixel(x, 7); // bottom
    }
    for (int y = 2; y <= 5; y++) {
      drawPixel(0, y); // left
      drawPixel(7, y); // right
    }
    drawPixel(1, 1);
    drawPixel(6, 1);
    drawPixel(1, 6);
    drawPixel(6, 6);

    // "i" letter
    drawPixel(3, 2);
    drawPixel(4, 2);
    drawPixel(3, 4);
    drawPixel(4, 4);
    drawPixel(3, 5);
    drawPixel(4, 5);
  }

  /// 8x8 pixel checkmark success icon.
  void _drawSuccessIcon(void Function(int x, int y) drawPixel) {
    // Circle outline
    for (int x = 2; x <= 5; x++) {
      drawPixel(x, 0);
      drawPixel(x, 7);
    }
    for (int y = 2; y <= 5; y++) {
      drawPixel(0, y);
      drawPixel(7, y);
    }
    drawPixel(1, 1);
    drawPixel(6, 1);
    drawPixel(1, 6);
    drawPixel(6, 6);

    // Checkmark
    drawPixel(2, 4);
    drawPixel(3, 5);
    drawPixel(4, 4);
    drawPixel(5, 3);
    drawPixel(6, 2);
  }

  /// 8x8 pixel warning triangle icon.
  void _drawWarningIcon(void Function(int x, int y) drawPixel) {
    // Triangle outline
    drawPixel(3, 0);
    drawPixel(4, 0);
    drawPixel(2, 1);
    drawPixel(5, 1);
    drawPixel(2, 2);
    drawPixel(5, 2);
    drawPixel(1, 3);
    drawPixel(6, 3);
    drawPixel(1, 4);
    drawPixel(6, 4);
    drawPixel(0, 5);
    drawPixel(7, 5);
    drawPixel(0, 6);
    drawPixel(7, 6);
    for (int x = 0; x <= 7; x++) {
      drawPixel(x, 7);
    }

    // Exclamation mark
    drawPixel(3, 2);
    drawPixel(4, 2);
    drawPixel(3, 3);
    drawPixel(4, 3);
    drawPixel(3, 4);
    drawPixel(4, 4);
    drawPixel(3, 6);
    drawPixel(4, 6);
  }

  /// 8x8 pixel X error icon.
  void _drawErrorIcon(void Function(int x, int y) drawPixel) {
    // Circle outline
    for (int x = 2; x <= 5; x++) {
      drawPixel(x, 0);
      drawPixel(x, 7);
    }
    for (int y = 2; y <= 5; y++) {
      drawPixel(0, y);
      drawPixel(7, y);
    }
    drawPixel(1, 1);
    drawPixel(6, 1);
    drawPixel(1, 6);
    drawPixel(6, 6);

    // X mark
    drawPixel(2, 2);
    drawPixel(5, 2);
    drawPixel(3, 3);
    drawPixel(4, 3);
    drawPixel(3, 4);
    drawPixel(4, 4);
    drawPixel(2, 5);
    drawPixel(5, 5);
  }

  @override
  bool shouldRepaint(covariant _PixelIconPainter oldDelegate) {
    return oldDelegate.type != type ||
        oldDelegate.color != color ||
        oldDelegate.pixelSize != pixelSize;
  }
}
