import 'dart:ui';

import 'package:flutter/material.dart';

/// Indicator style for the active icon in PixelBottomBar.
enum PixelBottomBarIndicatorStyle {
  /// Shows a highlighted background behind the active icon.
  highlight,
  /// Shows a line under the active icon instead of highlight.
  underline,
}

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

  /// Color of the highlight behind the active icon.
  final Color activeHighlightColor;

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

  /// Optional badge counts for each icon (use null or 0 for no badge).
  final List<int?>? badges;

  /// Badge background color.
  final Color badgeColor;

  /// Badge text color.
  final Color badgeTextColor;

  /// Whether to show indicator line under active icon (in addition to highlight).
  final bool showActiveIndicator;

  /// Active indicator color.
  final Color activeIndicatorColor;

  /// Style of active indicator: 'highlight' shows background behind icon,
  /// 'underline' shows line under icon instead of highlight.
  final PixelBottomBarIndicatorStyle indicatorStyle;

  /// Whether to use translucent blur effect.
  final bool useBlur;

  /// Blur intensity (sigma) when useBlur is true.
  final double blurSigma;

  const PixelBottomBar({
    super.key,
    required this.currentIndex,
    required this.icons,
    this.onTap,
    this.gradient,
    this.backgroundColor = const Color(0xFF1F2937), // Dark neutral gray (no blue)
    this.activeHighlightColor = const Color(0xFF374151), // Neutral gray highlight
    this.activeIconColor = Colors.white,
    this.inactiveIconColor = const Color(0xFF9CA3AF), // Lighter gray for better contrast
    this.borderColor = const Color(0xFF374151), // Neutral gray border
    this.pixelSize = 3.0,
    this.height = 56,
    this.horizontalMargin = 16,
    this.useSteppedCorners = true,
    this.showActiveGlow = false,
    this.iconSize = 24,
    this.badges,
    this.badgeColor = const Color(0xFFE53935),
    this.badgeTextColor = Colors.white,
    this.showActiveIndicator = false,
    this.activeIndicatorColor = const Color(0xFFE53935), // Red underline
    this.indicatorStyle = PixelBottomBarIndicatorStyle.underline,
    this.useBlur = true, // Enable blur by default for translucent effect
    this.blurSigma = 10.0,
  });

  @override
  Widget build(BuildContext context) {
    final content = Padding(
      padding: EdgeInsets.symmetric(horizontal: pixelSize * 6),
      child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: icons.asMap().entries.map((entry) {
              final index = entry.key;
              final icon = entry.value;
              final isActive = currentIndex == index;
              final badgeCount = badges != null && index < badges!.length
                  ? badges![index]
                  : null;

              return GestureDetector(
                onTap: () => onTap?.call(index),
                behavior: HitTestBehavior.opaque,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        // Active highlight with pixelated corners (only for highlight style)
                        if (isActive && indicatorStyle == PixelBottomBarIndicatorStyle.highlight)
                          CustomPaint(
                            painter: _PixelHighlightPainter(
                              color: activeHighlightColor,
                              pixelSize: pixelSize,
                              glowColor: showActiveGlow
                                  ? activeIconColor.withValues(alpha: 0.3)
                                  : null,
                            ),
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: pixelSize * 5,
                                vertical: pixelSize * 3,
                              ),
                              child: Icon(
                                icon,
                                size: iconSize,
                                color: activeIconColor,
                              ),
                            ),
                          )
                        else
                          Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: pixelSize * 5,
                              vertical: pixelSize * 3,
                            ),
                            child: Icon(
                              icon,
                              size: iconSize,
                              color: isActive ? activeIconColor : inactiveIconColor,
                            ),
                          ),
                        // Badge
                        if (badgeCount != null && badgeCount > 0)
                          Positioned(
                            right: 0,
                            top: -4,
                            child: _PixelBadge(
                              count: badgeCount,
                              backgroundColor: badgeColor,
                              textColor: badgeTextColor,
                              pixelSize: pixelSize,
                            ),
                          ),
                      ],
                    ),
                    // Active indicator line (for underline style or showActiveIndicator)
                    if ((indicatorStyle == PixelBottomBarIndicatorStyle.underline || showActiveIndicator) && isActive)
                      Container(
                        margin: const EdgeInsets.only(top: 4),
                        width: iconSize + pixelSize * 4,
                        height: pixelSize,
                        color: activeIndicatorColor,
                      ),
                  ],
                ),
              );
            }).toList(),
      ),
    );

    return Container(
      margin: EdgeInsets.symmetric(horizontal: horizontalMargin),
      height: height,
      child: ClipPath(
        clipper: useSteppedCorners
            ? _PixelBarClipper(pixelSize: pixelSize)
            : null,
        child: useBlur
            ? BackdropFilter(
                filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
                child: CustomPaint(
                  painter: _PixelBottomBarPainter(
                    backgroundColor: backgroundColor.withValues(alpha: 0.7),
                    gradient: gradient,
                    borderColor: borderColor,
                    pixelSize: pixelSize,
                    useSteppedCorners: useSteppedCorners,
                  ),
                  child: content,
                ),
              )
            : CustomPaint(
                painter: _PixelBottomBarPainter(
                  backgroundColor: backgroundColor,
                  gradient: gradient,
                  borderColor: borderColor,
                  pixelSize: pixelSize,
                  useSteppedCorners: useSteppedCorners,
                ),
                child: content,
              ),
      ),
    );
  }
}

/// Custom clipper for stepped corner path.
class _PixelBarClipper extends CustomClipper<Path> {
  final double pixelSize;

  _PixelBarClipper({required this.pixelSize});

  @override
  Path getClip(Size size) {
    final p = pixelSize;
    final w = size.width;
    final h = size.height;
    const int steps = 4;

    // TRUE pixel art staircase - horizontal then vertical for each step
    final path = Path();
    path.moveTo(p * steps, 0);
    path.lineTo(w - p * steps, 0);

    // Top-right corner
    for (int i = 0; i < steps; i++) {
      path.lineTo(w - p * (steps - 1 - i), p * i);
      path.lineTo(w - p * (steps - 1 - i), p * (i + 1));
    }

    path.lineTo(w, h - p * steps);

    // Bottom-right corner
    for (int i = 0; i < steps; i++) {
      path.lineTo(w - p * i, h - p * (steps - 1 - i));
      path.lineTo(w - p * (i + 1), h - p * (steps - 1 - i));
    }

    path.lineTo(p * steps, h);

    // Bottom-left corner
    for (int i = 0; i < steps; i++) {
      path.lineTo(p * (steps - 1 - i), h - p * i);
      path.lineTo(p * (steps - 1 - i), h - p * (i + 1));
    }

    path.lineTo(0, p * steps);

    // Top-left corner
    for (int i = 0; i < steps; i++) {
      path.lineTo(p * i, p * (steps - 1 - i));
      path.lineTo(p * (i + 1), p * (steps - 1 - i));
    }

    path.close();
    return path;
  }

  @override
  bool shouldReclip(_PixelBarClipper oldClipper) =>
      oldClipper.pixelSize != pixelSize;
}

/// Pixelated badge widget for notifications.
class _PixelBadge extends StatelessWidget {
  final int count;
  final Color backgroundColor;
  final Color textColor;
  final double pixelSize;

  const _PixelBadge({
    required this.count,
    required this.backgroundColor,
    required this.textColor,
    required this.pixelSize,
  });

  @override
  Widget build(BuildContext context) {
    final displayText = count > 99 ? '99+' : count.toString();

    return CustomPaint(
      painter: _PixelBadgePainter(
        color: backgroundColor,
        pixelSize: pixelSize,
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: pixelSize * 2.5,
          vertical: pixelSize,
        ),
        child: Text(
          displayText,
          style: TextStyle(
            color: textColor,
            fontSize: 10,
            fontWeight: FontWeight.bold,
            height: 1,
          ),
        ),
      ),
    );
  }
}

/// Painter for pixelated badge.
class _PixelBadgePainter extends CustomPainter {
  final Color color;
  final double pixelSize;

  _PixelBadgePainter({
    required this.color,
    required this.pixelSize,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final p = pixelSize;

    // Draw pixelated circle/pill shape
    final path = Path();

    // Simple pixelated rectangle with cut corners
    path.moveTo(p, 0);
    path.lineTo(size.width - p, 0);
    path.lineTo(size.width, p);
    path.lineTo(size.width, size.height - p);
    path.lineTo(size.width - p, size.height);
    path.lineTo(p, size.height);
    path.lineTo(0, size.height - p);
    path.lineTo(0, p);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _PixelBadgePainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.pixelSize != pixelSize;
  }
}

/// Painter for the pixelated highlight behind active icon.
class _PixelHighlightPainter extends CustomPainter {
  final Color color;
  final double pixelSize;
  final Color? glowColor;

  _PixelHighlightPainter({
    required this.color,
    required this.pixelSize,
    this.glowColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final p = pixelSize;
    final w = size.width;
    final h = size.height;

    // Draw glow if enabled
    if (glowColor != null) {
      final glowPaint = Paint()
        ..color = glowColor!
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(-4, -4, w + 8, h + 8),
          Radius.circular(p * 3),
        ),
        glowPaint,
      );
    }

    final paint = Paint()..color = color;

    // Create stepped corner path for highlight - TRUE pixel art staircase style
    // Each step is horizontal then vertical (or vice versa) - no diagonals!
    final path = Path();
    const int steps = 2; // Smaller steps for highlight

    // Start top-left after corner steps
    path.moveTo(p * steps, 0);

    // Top edge
    path.lineTo(w - p * steps, 0);

    // Top-right corner - staircase down
    for (int i = 0; i < steps; i++) {
      path.lineTo(w - p * (steps - 1 - i), p * i);
      path.lineTo(w - p * (steps - 1 - i), p * (i + 1));
    }

    // Right edge
    path.lineTo(w, h - p * steps);

    // Bottom-right corner - staircase left
    for (int i = 0; i < steps; i++) {
      path.lineTo(w - p * i, h - p * (steps - 1 - i));
      path.lineTo(w - p * (i + 1), h - p * (steps - 1 - i));
    }

    // Bottom edge
    path.lineTo(p * steps, h);

    // Bottom-left corner - staircase up
    for (int i = 0; i < steps; i++) {
      path.lineTo(p * (steps - 1 - i), h - p * i);
      path.lineTo(p * (steps - 1 - i), h - p * (i + 1));
    }

    // Left edge
    path.lineTo(0, p * steps);

    // Top-left corner - staircase right
    for (int i = 0; i < steps; i++) {
      path.lineTo(p * i, p * (steps - 1 - i));
      path.lineTo(p * (i + 1), p * (steps - 1 - i));
    }

    path.close();

    canvas.drawPath(path, paint);

    // Draw subtle border
    final borderPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.1)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    canvas.drawPath(path, borderPaint);
  }

  @override
  bool shouldRepaint(covariant _PixelHighlightPainter oldDelegate) {
    return oldDelegate.color != color ||
           oldDelegate.pixelSize != pixelSize ||
           oldDelegate.glowColor != glowColor;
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
    final borderPaint = Paint()
      ..color = borderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = p;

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
      canvas.drawRRect(rrect, borderPaint);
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

    // Fixed number of steps for consistent pixel look
    const int steps = 4;

    // Create the stepped path - TRUE pixel art staircase style
    // Each step is horizontal then vertical (or vice versa) - no diagonals!
    final path = Path();

    // Start from top-left, after stepped corner
    path.moveTo(p * steps, 0);

    // Top edge
    path.lineTo(w - p * steps, 0);

    // Top-right corner - staircase down (horizontal right, then vertical down)
    for (int i = 0; i < steps; i++) {
      // Horizontal step right
      path.lineTo(w - p * (steps - 1 - i), p * i);
      // Vertical step down
      path.lineTo(w - p * (steps - 1 - i), p * (i + 1));
    }

    // Right edge
    path.lineTo(w, h - p * steps);

    // Bottom-right corner - staircase left (vertical down, then horizontal left)
    for (int i = 0; i < steps; i++) {
      // Vertical step down
      path.lineTo(w - p * i, h - p * (steps - 1 - i));
      // Horizontal step left
      path.lineTo(w - p * (i + 1), h - p * (steps - 1 - i));
    }

    // Bottom edge
    path.lineTo(p * steps, h);

    // Bottom-left corner - staircase up (horizontal left, then vertical up)
    for (int i = 0; i < steps; i++) {
      // Horizontal step left
      path.lineTo(p * (steps - 1 - i), h - p * i);
      // Vertical step up
      path.lineTo(p * (steps - 1 - i), h - p * (i + 1));
    }

    // Left edge
    path.lineTo(0, p * steps);

    // Top-left corner - staircase right (vertical up, then horizontal right)
    for (int i = 0; i < steps; i++) {
      // Vertical step up
      path.lineTo(p * i, p * (steps - 1 - i));
      // Horizontal step right
      path.lineTo(p * (i + 1), p * (steps - 1 - i));
    }

    path.close();

    // Draw background
    canvas.drawPath(path, bgPaint);

    // Draw border
    canvas.drawPath(path, borderPaint);

    // Draw highlight on top edge
    final highlightPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.08)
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

/// A pixelated bottom navigation bar item model with badge support.
class PixelBottomBarItem {
  /// The icon to display.
  final IconData icon;

  /// Optional label for the item.
  final String? label;

  /// Optional custom widget for the icon.
  final Widget? customIcon;

  /// Optional badge count (0 or null = no badge).
  final int? badgeCount;

  const PixelBottomBarItem({
    required this.icon,
    this.label,
    this.customIcon,
    this.badgeCount,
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

  /// Color of the highlight behind the active item.
  final Color activeHighlightColor;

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

  /// Badge background color.
  final Color badgeColor;

  /// Badge text color.
  final Color badgeTextColor;

  /// Whether to show a glow effect on the active icon.
  final bool showActiveGlow;

  /// Whether to use translucent blur effect.
  final bool useBlur;

  /// Blur intensity (sigma) when useBlur is true.
  final double blurSigma;

  /// Style of active indicator: 'highlight' shows background behind icon,
  /// 'underline' shows line under icon instead of highlight.
  final PixelBottomBarIndicatorStyle indicatorStyle;

  /// Active indicator color for underline style.
  final Color activeIndicatorColor;

  const PixelBottomBarAdvanced({
    super.key,
    required this.currentIndex,
    required this.items,
    this.onTap,
    this.gradient,
    this.backgroundColor = const Color(0xFF1F2937), // Dark neutral gray (no blue)
    this.activeHighlightColor = const Color(0xFF374151), // Neutral gray highlight
    this.activeIconColor = Colors.white,
    this.inactiveIconColor = const Color(0xFF9CA3AF), // Lighter gray for better contrast
    this.borderColor = const Color(0xFF374151), // Neutral gray border
    this.pixelSize = 3.0,
    this.height = 56,
    this.horizontalMargin = 16,
    this.useSteppedCorners = true,
    this.showLabels = false,
    this.labelStyle,
    this.iconSize = 24,
    this.badgeColor = const Color(0xFFE53935),
    this.badgeTextColor = Colors.white,
    this.showActiveGlow = false,
    this.useBlur = true, // Enable blur by default for translucent effect
    this.blurSigma = 10.0,
    this.indicatorStyle = PixelBottomBarIndicatorStyle.underline,
    this.activeIndicatorColor = const Color(0xFFE53935), // Red underline
  });

  @override
  Widget build(BuildContext context) {
    final content = Padding(
      padding: EdgeInsets.symmetric(horizontal: pixelSize * 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: items.asMap().entries.map((entry) {
              final index = entry.key;
              final item = entry.value;
              final isActive = currentIndex == index;

              return GestureDetector(
                onTap: () => onTap?.call(index),
                behavior: HitTestBehavior.opaque,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        // Active highlight with pixelated corners (only for highlight style)
                        if (isActive && indicatorStyle == PixelBottomBarIndicatorStyle.highlight)
                          CustomPaint(
                            painter: _PixelHighlightPainter(
                              color: activeHighlightColor,
                              pixelSize: pixelSize,
                              glowColor: showActiveGlow
                                  ? activeIconColor.withValues(alpha: 0.3)
                                  : null,
                            ),
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: pixelSize * 5,
                                vertical: pixelSize * 3,
                              ),
                              child: item.customIcon ??
                                  Icon(
                                    item.icon,
                                    size: iconSize,
                                    color: activeIconColor,
                                  ),
                            ),
                          )
                        else
                          Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: pixelSize * 5,
                              vertical: pixelSize * 3,
                            ),
                            child: item.customIcon ??
                                Icon(
                                  item.icon,
                                  size: iconSize,
                                  color: isActive ? activeIconColor : inactiveIconColor,
                                ),
                          ),
                        // Badge
                        if (item.badgeCount != null && item.badgeCount! > 0)
                          Positioned(
                            right: 0,
                            top: -4,
                            child: _PixelBadge(
                              count: item.badgeCount!,
                              backgroundColor: badgeColor,
                              textColor: badgeTextColor,
                              pixelSize: pixelSize,
                            ),
                          ),
                      ],
                    ),
                    // Active indicator line (for underline style)
                    if (indicatorStyle == PixelBottomBarIndicatorStyle.underline && isActive)
                      Container(
                        margin: const EdgeInsets.only(top: 4),
                        width: iconSize + pixelSize * 4,
                        height: pixelSize,
                        color: activeIndicatorColor,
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
              );
            }).toList(),
      ),
    );

    return Container(
      margin: EdgeInsets.symmetric(horizontal: horizontalMargin),
      height: showLabels ? height + 20 : height,
      child: ClipPath(
        clipper: useSteppedCorners
            ? _PixelBarClipper(pixelSize: pixelSize)
            : null,
        child: useBlur
            ? BackdropFilter(
                filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
                child: CustomPaint(
                  painter: _PixelBottomBarPainter(
                    backgroundColor: backgroundColor.withValues(alpha: 0.7),
                    gradient: gradient,
                    borderColor: borderColor,
                    pixelSize: pixelSize,
                    useSteppedCorners: useSteppedCorners,
                  ),
                  child: content,
                ),
              )
            : CustomPaint(
                painter: _PixelBottomBarPainter(
                  backgroundColor: backgroundColor,
                  gradient: gradient,
                  borderColor: borderColor,
                  pixelSize: pixelSize,
                  useSteppedCorners: useSteppedCorners,
                ),
                child: content,
              ),
      ),
    );
  }
}
