import 'package:flutter/material.dart';

/// Pixel-art style notification card with avatar, title and action text.
/// Inspired by retro game UI notifications.
///
/// Features:
/// - Pixel-perfect raised border style
/// - Optional avatar with pixel border
/// - Title and action text in pixel font
/// - Customizable colors and sizes
/// - Optional press animation
/// - Scanline overlay option
class PixelNotificationCard extends StatefulWidget {
  final String title;
  final String action;
  final Widget? avatar;
  final VoidCallback? onTap;
  final Color backgroundColor;
  final Color borderColor;
  final Color highlightColor;
  final Color shadowColor;
  final Color titleColor;
  final Color actionColor;
  final double borderWidth;
  final double width;
  final double? height;
  final EdgeInsets padding;
  final TextStyle? titleStyle;
  final TextStyle? actionStyle;
  final bool showScanlines;
  final double avatarSize;
  final bool enablePressAnimation;

  const PixelNotificationCard({
    super.key,
    required this.title,
    required this.action,
    this.avatar,
    this.onTap,
    this.backgroundColor = const Color(0xFF2A2D3A),
    this.borderColor = const Color(0xFF3D4155),
    this.highlightColor = const Color(0xFF4A4E65),
    this.shadowColor = const Color(0xFF1A1C24),
    this.titleColor = Colors.white,
    this.actionColor = const Color(0xFF8A8E9E),
    this.borderWidth = 3.0,
    this.width = 280,
    this.height,
    this.padding = const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    this.titleStyle,
    this.actionStyle,
    this.showScanlines = false,
    this.avatarSize = 44,
    this.enablePressAnimation = true,
  });

  @override
  State<PixelNotificationCard> createState() => _PixelNotificationCardState();
}

class _PixelNotificationCardState extends State<PixelNotificationCard> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final defaultTitleStyle = widget.titleStyle ??
        TextStyle(
          fontFamily: 'PressStart2P',
          fontSize: 11,
          color: widget.titleColor,
          letterSpacing: 0.5,
          height: 1.2,
        );

    final defaultActionStyle = widget.actionStyle ??
        TextStyle(
          fontFamily: 'PressStart2P',
          fontSize: 8,
          color: widget.actionColor,
          letterSpacing: 0.5,
          height: 1.2,
        );

    return GestureDetector(
      onTapDown: widget.onTap != null && widget.enablePressAnimation
          ? (_) => setState(() => _isPressed = true)
          : null,
      onTapUp: widget.onTap != null
          ? (_) {
              setState(() => _isPressed = false);
              widget.onTap?.call();
            }
          : null,
      onTapCancel: widget.onTap != null && widget.enablePressAnimation
          ? () => setState(() => _isPressed = false)
          : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 100),
        width: widget.width,
        height: widget.height,
        transform: _isPressed ? Matrix4.translationValues(1, 1, 0) : Matrix4.identity(),
        child: CustomPaint(
          painter: _PixelBorderPainter(
            backgroundColor: widget.backgroundColor,
            borderColor: widget.borderColor,
            highlightColor: widget.highlightColor,
            shadowColor: widget.shadowColor,
            borderWidth: widget.borderWidth,
            isPressed: _isPressed,
          ),
          child: Stack(
            children: [
              Padding(
                padding: widget.padding.add(EdgeInsets.all(widget.borderWidth)),
                child: Row(
                  children: [
                    if (widget.avatar != null) ...[
                      _buildAvatar(),
                      const SizedBox(width: 10),
                    ],
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            widget.title.toUpperCase(),
                            style: defaultTitleStyle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            widget.action.toUpperCase(),
                            style: defaultActionStyle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              if (widget.showScanlines)
                Positioned.fill(
                  child: IgnorePointer(
                    child: CustomPaint(
                      painter: _ScanlinePainter(),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAvatar() {
    return CustomPaint(
      painter: _PixelAvatarBorderPainter(
        borderColor: widget.borderColor,
        shadowColor: widget.shadowColor,
        backgroundColor: widget.backgroundColor,
        borderWidth: 2,
      ),
      child: Container(
        width: widget.avatarSize,
        height: widget.avatarSize,
        padding: const EdgeInsets.all(4),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(widget.avatarSize / 2),
          child: widget.avatar ??
              Container(
                color: widget.borderColor,
                child: Icon(
                  Icons.person,
                  color: widget.shadowColor,
                  size: widget.avatarSize * 0.6,
                ),
              ),
        ),
      ),
    );
  }
}

/// Custom painter for pixel-art style raised border effect
class _PixelBorderPainter extends CustomPainter {
  final Color backgroundColor;
  final Color borderColor;
  final Color highlightColor;
  final Color shadowColor;
  final double borderWidth;
  final bool isPressed;

  _PixelBorderPainter({
    required this.backgroundColor,
    required this.borderColor,
    required this.highlightColor,
    required this.shadowColor,
    required this.borderWidth,
    required this.isPressed,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;

    // Draw outer shadow (bottom-right)
    paint.color = shadowColor;
    canvas.drawRect(
      Rect.fromLTWH(borderWidth, borderWidth, size.width - borderWidth, size.height - borderWidth),
      paint,
    );

    // Draw main border
    paint.color = borderColor;
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width - borderWidth, size.height - borderWidth),
      paint,
    );

    // Draw inner highlight (top-left edges when not pressed)
    if (!isPressed) {
      paint.color = highlightColor;
      // Top edge
      canvas.drawRect(
        Rect.fromLTWH(borderWidth, borderWidth, size.width - borderWidth * 3, borderWidth),
        paint,
      );
      // Left edge
      canvas.drawRect(
        Rect.fromLTWH(borderWidth, borderWidth * 2, borderWidth, size.height - borderWidth * 4),
        paint,
      );
    }

    // Draw background
    paint.color = backgroundColor;
    canvas.drawRect(
      Rect.fromLTWH(
        borderWidth * 2,
        borderWidth * 2,
        size.width - borderWidth * 4,
        size.height - borderWidth * 4,
      ),
      paint,
    );

    // Draw inner shadow (bottom-right edges inside the card)
    paint.color = shadowColor.withOpacity(0.5);
    // Bottom inner edge
    canvas.drawRect(
      Rect.fromLTWH(
        borderWidth * 2,
        size.height - borderWidth * 3,
        size.width - borderWidth * 4,
        borderWidth * 0.5,
      ),
      paint,
    );
    // Right inner edge
    canvas.drawRect(
      Rect.fromLTWH(
        size.width - borderWidth * 3,
        borderWidth * 2,
        borderWidth * 0.5,
        size.height - borderWidth * 4,
      ),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _PixelBorderPainter oldDelegate) {
    return oldDelegate.backgroundColor != backgroundColor ||
        oldDelegate.borderColor != borderColor ||
        oldDelegate.highlightColor != highlightColor ||
        oldDelegate.shadowColor != shadowColor ||
        oldDelegate.borderWidth != borderWidth ||
        oldDelegate.isPressed != isPressed;
  }
}

/// Custom painter for circular avatar with pixel border
class _PixelAvatarBorderPainter extends CustomPainter {
  final Color borderColor;
  final Color shadowColor;
  final Color backgroundColor;
  final double borderWidth;

  _PixelAvatarBorderPainter({
    required this.borderColor,
    required this.shadowColor,
    required this.backgroundColor,
    required this.borderWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    final paint = Paint()..style = PaintingStyle.fill;

    // Draw shadow circle (offset)
    paint.color = shadowColor;
    canvas.drawCircle(
      Offset(center.dx + borderWidth, center.dy + borderWidth),
      radius - borderWidth,
      paint,
    );

    // Draw border circle
    paint.color = borderColor;
    canvas.drawCircle(center, radius - borderWidth, paint);

    // Draw inner circle
    paint.color = backgroundColor;
    canvas.drawCircle(center, radius - borderWidth * 2.5, paint);
  }

  @override
  bool shouldRepaint(covariant _PixelAvatarBorderPainter oldDelegate) {
    return oldDelegate.borderColor != borderColor ||
        oldDelegate.shadowColor != shadowColor ||
        oldDelegate.backgroundColor != backgroundColor ||
        oldDelegate.borderWidth != borderWidth;
  }
}

/// Simple scanline painter for overlay effect
class _ScanlinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.black.withOpacity(0.1)
      ..strokeWidth = 1;

    for (double y = 0; y < size.height; y += 3) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Default pixel avatar with person icon
class PixelAvatar extends StatelessWidget {
  final Color backgroundColor;
  final Color iconColor;
  final double size;

  const PixelAvatar({
    super.key,
    this.backgroundColor = const Color(0xFF3D4155),
    this.iconColor = const Color(0xFF5A5E72),
    this.size = 36,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: backgroundColor,
        shape: BoxShape.circle,
      ),
      child: Icon(
        Icons.person,
        color: iconColor,
        size: size * 0.6,
      ),
    );
  }
}
