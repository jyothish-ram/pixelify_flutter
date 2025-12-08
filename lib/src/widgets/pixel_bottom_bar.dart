import 'package:flutter/material.dart';

/// A pixelated bottom navigation bar with stepped corners and retro styling.
class PixelBottomBar extends StatelessWidget {
  /// The currently selected icon index.
  final int currentIndex;

  /// List of icons to display in the bar.
  final List<IconData> icons;

  /// Callback when an icon is tapped.
  final ValueChanged<int>? onTap;

  /// Background gradient for the bar.
  final LinearGradient? gradient;

  /// Background color (used if gradient is null).
  final Color backgroundColor;

  /// Color of the circle behind the active icon.
  final Color activeCircleColor;

  /// Color of the active icon.
  final Color activeIconColor;

  /// Color of inactive icons.
  final Color inactiveIconColor;

  /// Border color.
  final Color borderColor;

  /// Pixel size for the stepped corners.
  final double pixelSize;

  /// Height of the bar.
  final double height;

  /// Horizontal margin around the bar.
  final double horizontalMargin;

  /// Whether to show the stepped corner pixel effect.
  final bool useSteppedCorners;

  /// Whether to show a glow effect on the active icon.
  final bool showActiveGlow;

  /// Icon size.
  final double iconSize;

  const PixelBottomBar({
    super.key,
    required this.currentIndex,
    required this.icons,
    this.onTap,
    this.gradient,
    this.backgroundColor = const Color(0xFF2A2D3A),
    this.activeCircleColor = const Color(0xFF3D4155),
    this.activeIconColor = Colors.white,
    this.inactiveIconColor = const Color(0xFF6B7280),
    this.borderColor = const Color(0xFF3D4155),
    this.pixelSize = 2.0,
    this.height = 60,
    this.horizontalMargin = 24,
    this.useSteppedCorners = true,
    this.showActiveGlow = false,
    this.iconSize = 24,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: horizontalMargin),
      height: height,
      child: CustomPaint(
        painter: _PixelBottomBarPainter(
          backgroundColor: backgroundColor,
          gradient: gradient,
          borderColor: borderColor,
          pixelSize: pixelSize,
          useSteppedCorners: useSteppedCorners,
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: pixelSize * 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: icons.asMap().entries.map((entry) {
              final index = entry.key;
              final icon = entry.value;
              final isActive = currentIndex == index;

              return GestureDetector(
                onTap: () => onTap?.call(index),
                behavior: HitTestBehavior.opaque,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: isActive ? activeCircleColor : Colors.transparent,
                    borderRadius: BorderRadius.circular(pixelSize * 4),
                    boxShadow: isActive && showActiveGlow
                        ? [
                            BoxShadow(
                              color: activeIconColor.withValues(alpha: 0.3),
                              blurRadius: 8,
                              spreadRadius: 2,
                            ),
                          ]
                        : null,
                  ),
                  child: Icon(
                    icon,
                    size: iconSize,
                    color: isActive ? activeIconColor : inactiveIconColor,
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}

/// Painter for the pixel bottom bar with stepped corners.
class _PixelBottomBarPainter extends CustomPainter {
  final Color backgroundColor;
  final LinearGradient? gradient;
  final Color borderColor;
  final double pixelSize;
  final bool useSteppedCorners;

  _PixelBottomBarPainter({
    required this.backgroundColor,
    this.gradient,
    required this.borderColor,
    required this.pixelSize,
    required this.useSteppedCorners,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final double p = pixelSize;
    final double w = size.width;
    final double h = size.height;

    // Background paint
    final bgPaint = Paint();
    if (gradient != null) {
      bgPaint.shader = gradient!.createShader(Rect.fromLTWH(0, 0, w, h));
    } else {
      bgPaint.color = backgroundColor;
    }

    // Border paint
    final borderPaint = Paint()..color = borderColor;

    if (useSteppedCorners) {
      // Draw stepped corner background
      _drawSteppedBackground(canvas, size, bgPaint, borderPaint, p);
    } else {
      // Draw simple rounded rectangle
      final rrect = RRect.fromRectAndRadius(
        Rect.fromLTWH(0, 0, w, h),
        Radius.circular(h / 2),
      );
      canvas.drawRRect(rrect, bgPaint);
      canvas.drawRRect(
        rrect,
        borderPaint
          ..style = PaintingStyle.stroke
          ..strokeWidth = p,
      );
    }
  }

  void _drawSteppedBackground(
    Canvas canvas,
    Size size,
    Paint bgPaint,
    Paint borderPaint,
    double p,
  ) {
    final double w = size.width;
    final double h = size.height;

    // Number of stepped pixels on each corner
    final int steps = (h / (2 * p)).floor().clamp(2, 8);

    // Create the stepped path
    final path = Path();

    // Start from top-left, after stepped corner
    path.moveTo(p * steps, 0);

    // Top edge
    path.lineTo(w - p * steps, 0);

    // Top-right stepped corner
    for (int i = steps - 1; i >= 0; i--) {
      path.lineTo(w - p * i, p * (steps - i));
    }

    // Right edge
    path.lineTo(w, h - p * steps);

    // Bottom-right stepped corner
    for (int i = 0; i < steps; i++) {
      path.lineTo(w - p * (i + 1), h - p * (steps - i - 1));
    }

    // Bottom edge
    path.lineTo(p * steps, h);

    // Bottom-left stepped corner
    for (int i = steps - 1; i >= 0; i--) {
      path.lineTo(p * i, h - p * (steps - i));
    }

    // Left edge
    path.lineTo(0, p * steps);

    // Top-left stepped corner
    for (int i = 0; i < steps; i++) {
      path.lineTo(p * (i + 1), p * (steps - i - 1));
    }

    path.close();

    // Draw background
    canvas.drawPath(path, bgPaint);

    // Draw border
    canvas.drawPath(
      path,
      borderPaint
        ..style = PaintingStyle.stroke
        ..strokeWidth = p,
    );

    // Draw highlight on top edge
    final highlightPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.1)
      ..strokeWidth = p;

    canvas.drawLine(
      Offset(p * steps, p),
      Offset(w - p * steps, p),
      highlightPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _PixelBottomBarPainter oldDelegate) {
    return oldDelegate.backgroundColor != backgroundColor ||
        oldDelegate.gradient != gradient ||
        oldDelegate.borderColor != borderColor ||
        oldDelegate.pixelSize != pixelSize ||
        oldDelegate.useSteppedCorners != useSteppedCorners;
  }
}

/// A pixelated bottom navigation bar item model.
class PixelBottomBarItem {
  /// The icon to display.
  final IconData icon;

  /// Optional label for the item.
  final String? label;

  /// Optional custom widget for the icon.
  final Widget? customIcon;

  const PixelBottomBarItem({
    required this.icon,
    this.label,
    this.customIcon,
  });
}

/// A more customizable version of PixelBottomBar with item models.
class PixelBottomBarAdvanced extends StatelessWidget {
  /// The currently selected item index.
  final int currentIndex;

  /// List of items to display in the bar.
  final List<PixelBottomBarItem> items;

  /// Callback when an item is tapped.
  final ValueChanged<int>? onTap;

  /// Background gradient for the bar.
  final LinearGradient? gradient;

  /// Background color (used if gradient is null).
  final Color backgroundColor;

  /// Color of the circle behind the active item.
  final Color activeCircleColor;

  /// Color of the active icon.
  final Color activeIconColor;

  /// Color of inactive icons.
  final Color inactiveIconColor;

  /// Border color.
  final Color borderColor;

  /// Pixel size for the stepped corners.
  final double pixelSize;

  /// Height of the bar.
  final double height;

  /// Horizontal margin around the bar.
  final double horizontalMargin;

  /// Whether to show the stepped corner pixel effect.
  final bool useSteppedCorners;

  /// Whether to show labels.
  final bool showLabels;

  /// Label style.
  final TextStyle? labelStyle;

  /// Icon size.
  final double iconSize;

  const PixelBottomBarAdvanced({
    super.key,
    required this.currentIndex,
    required this.items,
    this.onTap,
    this.gradient,
    this.backgroundColor = const Color(0xFF2A2D3A),
    this.activeCircleColor = const Color(0xFF3D4155),
    this.activeIconColor = Colors.white,
    this.inactiveIconColor = const Color(0xFF6B7280),
    this.borderColor = const Color(0xFF3D4155),
    this.pixelSize = 2.0,
    this.height = 60,
    this.horizontalMargin = 24,
    this.useSteppedCorners = true,
    this.showLabels = false,
    this.labelStyle,
    this.iconSize = 24,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: horizontalMargin),
      height: showLabels ? height + 16 : height,
      child: CustomPaint(
        painter: _PixelBottomBarPainter(
          backgroundColor: backgroundColor,
          gradient: gradient,
          borderColor: borderColor,
          pixelSize: pixelSize,
          useSteppedCorners: useSteppedCorners,
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: pixelSize * 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: items.asMap().entries.map((entry) {
              final index = entry.key;
              final item = entry.value;
              final isActive = currentIndex == index;

              return GestureDetector(
                onTap: () => onTap?.call(index),
                behavior: HitTestBehavior.opaque,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: isActive ? activeCircleColor : Colors.transparent,
                    borderRadius: BorderRadius.circular(pixelSize * 4),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      item.customIcon ??
                          Icon(
                            item.icon,
                            size: iconSize,
                            color: isActive ? activeIconColor : inactiveIconColor,
                          ),
                      if (showLabels && item.label != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          item.label!,
                          style: labelStyle ??
                              TextStyle(
                                fontSize: 10,
                                color: isActive ? activeIconColor : inactiveIconColor,
                              ),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}
