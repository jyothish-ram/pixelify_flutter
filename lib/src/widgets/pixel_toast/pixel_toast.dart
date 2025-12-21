import 'package:flutter/material.dart';
import '../../core/pixel_theme.dart';
import 'pixel_toast_type.dart';
import 'pixel_toast_style.dart';
import 'pixel_toast_painters.dart';
import 'pixel_toast_progress.dart';
import 'pixel_toast_icon.dart';

/// A pixel-art styled toast notification widget.
///
/// This widget provides a retro game UI style toast with stepped corners,
/// 3D bevel effects, and pixel-perfect rendering.
///
/// {@tool snippet}
/// Basic usage:
/// ```dart
/// PixelToast(
///   type: PixelToastType.success,
///   title: 'QUEST COMPLETE',
///   description: 'You have defeated the dragon!',
/// )
/// ```
/// {@end-tool}
class PixelToast extends StatefulWidget {
  /// The type of toast (info, success, warning, error, custom).
  final PixelToastType type;

  /// Visual style of the toast.
  final PixelToastStyle style;

  /// Title text displayed in the toast.
  final String? title;

  /// Description text displayed below the title.
  final String? description;

  /// Custom widget to display instead of title/description.
  final Widget? child;

  /// Custom icon to override the default type icon.
  final IconData? icon;

  /// Whether to show the icon.
  final bool showIcon;

  /// Whether to show the close button.
  final bool showCloseButton;

  /// Called when the close button is tapped.
  final VoidCallback? onClose;

  /// Called when the toast is tapped.
  final VoidCallback? onTap;

  /// Width of the toast.
  final double? width;

  /// Minimum height of the toast.
  final double? minHeight;

  /// Padding inside the toast.
  final EdgeInsets padding;

  /// Size of each pixel unit.
  final double pixelSize;

  /// Background color override.
  final Color? backgroundColor;

  /// Border color override.
  final Color? borderColor;

  /// Primary/accent color override (icon, progress bar).
  final Color? primaryColor;

  /// Title text color override.
  final Color? titleColor;

  /// Description text color override.
  final Color? descriptionColor;

  /// Title text style override.
  final TextStyle? titleStyle;

  /// Description text style override.
  final TextStyle? descriptionStyle;

  /// Whether to show scanline overlay effect.
  final bool showScanlines;

  /// Whether to show a progress bar.
  final bool showProgressBar;

  /// Duration for auto-close progress bar.
  final Duration? autoCloseDuration;

  /// Whether the progress timer is paused.
  final bool isProgressPaused;

  /// Called when progress completes.
  final VoidCallback? onProgressComplete;

  /// Whether to show an accent bar on the left.
  final bool showAccentBar;

  /// Number of corner steps (for pill style).
  final int cornerSteps;

  /// Whether to show drop shadow.
  final bool showShadow;

  /// Shadow offset.
  final Offset shadowOffset;

  /// Whether to enable press animation.
  final bool enablePressAnimation;

  /// Whether to use pixel-art icons.
  final bool usePixelArtIcons;

  /// Icon size.
  final double iconSize;

  /// Maximum lines for title.
  final int titleMaxLines;

  /// Maximum lines for description.
  final int descriptionMaxLines;

  const PixelToast({
    super.key,
    this.type = PixelToastType.info,
    this.style = PixelToastStyle.stepped,
    this.title,
    this.description,
    this.child,
    this.icon,
    this.showIcon = true,
    this.showCloseButton = true,
    this.onClose,
    this.onTap,
    this.width,
    this.minHeight,
    this.padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    this.pixelSize = 2.0,
    this.backgroundColor,
    this.borderColor,
    this.primaryColor,
    this.titleColor,
    this.descriptionColor,
    this.titleStyle,
    this.descriptionStyle,
    this.showScanlines = false,
    this.showProgressBar = false,
    this.autoCloseDuration,
    this.isProgressPaused = false,
    this.onProgressComplete,
    this.showAccentBar = true,
    this.cornerSteps = 3,
    this.showShadow = true,
    this.shadowOffset = const Offset(2, 2),
    this.enablePressAnimation = true,
    this.usePixelArtIcons = true,
    this.iconSize = 24.0,
    this.titleMaxLines = 2,
    this.descriptionMaxLines = 3,
  });

  @override
  State<PixelToast> createState() => _PixelToastState();
}

class _PixelToastState extends State<PixelToast> {
  bool _isPressed = false;

  // Color calculations
  Color get _backgroundColor {
    if (widget.backgroundColor != null) return widget.backgroundColor!;
    switch (widget.style) {
      case PixelToastStyle.filled:
        return widget.type.defaultColor;
      default:
        return const Color(0xFF2A2D3A);
    }
  }

  Color get _borderColor {
    return widget.borderColor ?? const Color(0xFF4A4E65);
  }

  Color get _primaryColor {
    return widget.primaryColor ?? widget.type.defaultColor;
  }

  Color get _borderLight {
    final hsl = HSLColor.fromColor(_backgroundColor);
    return hsl.withLightness((hsl.lightness + 0.15).clamp(0.0, 1.0)).toColor();
  }

  Color get _borderShadow {
    final hsl = HSLColor.fromColor(_backgroundColor);
    return hsl.withLightness((hsl.lightness - 0.15).clamp(0.0, 1.0)).toColor();
  }

  Color get _shadowColor {
    return _borderColor.withValues(alpha: 0.5);
  }

  Color get _titleColor {
    if (widget.titleColor != null) return widget.titleColor!;
    switch (widget.style) {
      case PixelToastStyle.filled:
        return Colors.white;
      default:
        return Colors.white;
    }
  }

  Color get _descriptionColor {
    if (widget.descriptionColor != null) return widget.descriptionColor!;
    switch (widget.style) {
      case PixelToastStyle.filled:
        return Colors.white.withValues(alpha: 0.8);
      default:
        return const Color(0xFF8A8E9E);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.maybeOf(context);
    final fontFamily = theme?.fontFamily ?? 'PressStart2P';

    final effectiveTitleStyle = widget.titleStyle ??
        TextStyle(
          fontFamily: fontFamily,
          fontSize: 10,
          color: _titleColor,
          letterSpacing: 0.5,
          height: 1.3,
        );

    final effectiveDescriptionStyle = widget.descriptionStyle ??
        TextStyle(
          fontFamily: fontFamily,
          fontSize: 8,
          color: _descriptionColor,
          letterSpacing: 0.3,
          height: 1.3,
        );

    // Calculate content padding based on style
    EdgeInsets contentPadding;
    final basePadding = widget.padding;
    switch (widget.style) {
      case PixelToastStyle.stepped:
      case PixelToastStyle.inset:
      case PixelToastStyle.minimal:
        final extra = widget.pixelSize * 2;
        contentPadding = EdgeInsets.only(
          left: basePadding.left + extra,
          right: basePadding.right + extra,
          top: basePadding.top + extra,
          bottom: basePadding.bottom + extra,
        );
        break;
      case PixelToastStyle.pill:
        final extraH = widget.pixelSize * (widget.cornerSteps + 1);
        final extraV = widget.pixelSize * 2;
        contentPadding = EdgeInsets.only(
          left: basePadding.left + extraH,
          right: basePadding.right + extraH,
          top: basePadding.top + extraV,
          bottom: basePadding.bottom + extraV,
        );
        break;
      case PixelToastStyle.filled:
        final extra = widget.pixelSize * 2;
        contentPadding = EdgeInsets.only(
          left: basePadding.left + extra,
          right: basePadding.right + extra,
          top: basePadding.top + extra,
          bottom: basePadding.bottom + extra,
        );
        break;
      case PixelToastStyle.simple:
        contentPadding = basePadding;
        break;
    }

    // Add padding for accent bar
    if (widget.showAccentBar && widget.style != PixelToastStyle.simple) {
      contentPadding = EdgeInsets.only(
        left: contentPadding.left + widget.pixelSize * 3,
        right: contentPadding.right,
        top: contentPadding.top,
        bottom: contentPadding.bottom,
      );
    }

    Widget content = _buildContent(
      effectiveTitleStyle,
      effectiveDescriptionStyle,
    );

    // Wrap with painter
    Widget paintedContent = widget.style == PixelToastStyle.simple
        ? Container(
            padding: contentPadding,
            child: content,
          )
        : CustomPaint(
            painter: _getPainter(),
            child: Padding(
              padding: contentPadding,
              child: content,
            ),
          );

    // Add progress bar
    if (widget.showProgressBar) {
      paintedContent = Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          paintedContent,
          Padding(
            padding: EdgeInsets.only(
              left: widget.pixelSize * 2,
              right: widget.pixelSize * 2,
              bottom: widget.pixelSize,
            ),
            child: widget.autoCloseDuration != null
                ? AnimatedPixelToastProgress(
                    duration: widget.autoCloseDuration!,
                    fillColor: _primaryColor,
                    backgroundColor: _backgroundColor,
                    pixelSize: widget.pixelSize,
                    isPaused: widget.isProgressPaused,
                    onComplete: widget.onProgressComplete,
                  )
                : PixelToastProgressBar(
                    progress: 0.5,
                    fillColor: _primaryColor,
                    backgroundColor: _backgroundColor,
                    pixelSize: widget.pixelSize,
                  ),
          ),
        ],
      );
    }

    // Add scanline overlay
    if (widget.showScanlines) {
      paintedContent = Stack(
        children: [
          paintedContent,
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: PixelToastScanlinePainter(),
              ),
            ),
          ),
        ],
      );
    }

    // Wrap with gesture detector
    Widget gestureWrapped = GestureDetector(
      onTap: widget.onTap,
      onTapDown: widget.enablePressAnimation && widget.onTap != null
          ? (_) => setState(() => _isPressed = true)
          : null,
      onTapUp: widget.enablePressAnimation && widget.onTap != null
          ? (_) => setState(() => _isPressed = false)
          : null,
      onTapCancel: widget.enablePressAnimation && widget.onTap != null
          ? () => setState(() => _isPressed = false)
          : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 100),
        width: widget.width,
        constraints: BoxConstraints(
          minHeight: widget.minHeight ?? 0,
        ),
        transform: _isPressed ? Matrix4.translationValues(1, 1, 0) : Matrix4.identity(),
        child: paintedContent,
      ),
    );

    return gestureWrapped;
  }

  Widget _buildContent(TextStyle titleStyle, TextStyle descriptionStyle) {
    if (widget.child != null) {
      return widget.child!;
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Icon
        if (widget.showIcon) ...[
          PixelToastIcon(
            type: widget.type,
            icon: widget.icon,
            color: _primaryColor,
            size: widget.iconSize,
            pixelSize: widget.pixelSize,
            usePixelArt: widget.usePixelArtIcons,
          ),
          SizedBox(width: widget.pixelSize * 4),
        ],

        // Title and description
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (widget.title != null)
                Text(
                  widget.title!.toUpperCase(),
                  style: titleStyle,
                  maxLines: widget.titleMaxLines,
                  overflow: TextOverflow.ellipsis,
                ),
              if (widget.title != null && widget.description != null)
                SizedBox(height: widget.pixelSize * 2),
              if (widget.description != null)
                Text(
                  widget.description!.toUpperCase(),
                  style: descriptionStyle,
                  maxLines: widget.descriptionMaxLines,
                  overflow: TextOverflow.ellipsis,
                ),
            ],
          ),
        ),

        // Close button
        if (widget.showCloseButton) ...[
          SizedBox(width: widget.pixelSize * 2),
          GestureDetector(
            onTap: widget.onClose,
            child: _buildCloseButton(),
          ),
        ],
      ],
    );
  }

  Widget _buildCloseButton() {
    return SizedBox(
      width: widget.pixelSize * 8,
      height: widget.pixelSize * 8,
      child: CustomPaint(
        painter: _PixelCloseButtonPainter(
          color: _descriptionColor,
          pixelSize: widget.pixelSize,
        ),
      ),
    );
  }

  CustomPainter _getPainter() {
    switch (widget.style) {
      case PixelToastStyle.stepped:
        return PixelSteppedBorderPainter(
          backgroundColor: _backgroundColor,
          borderColor: _borderColor,
          borderLight: _borderLight,
          borderShadow: _borderShadow,
          pixelSize: widget.pixelSize,
          accentColor: widget.showAccentBar ? _primaryColor : null,
          showAccentBar: widget.showAccentBar,
        );
      case PixelToastStyle.pill:
        return PixelPillBorderPainter(
          backgroundColor: _backgroundColor,
          borderColor: _borderColor,
          shadowColor: _shadowColor,
          pixelSize: widget.pixelSize,
          steps: widget.cornerSteps,
          showShadow: widget.showShadow,
          shadowOffset: widget.shadowOffset,
          accentColor: widget.showAccentBar ? _primaryColor : null,
        );
      case PixelToastStyle.inset:
        return PixelInsetBorderPainter(
          backgroundColor: _backgroundColor,
          borderColor: _borderColor,
          highlightColor: _borderLight,
          shadowColor: _borderShadow,
          pixelSize: widget.pixelSize,
          accentColor: widget.showAccentBar ? _primaryColor : null,
        );
      case PixelToastStyle.filled:
        return PixelFilledBorderPainter(
          fillColor: _backgroundColor,
          borderColor: _borderShadow,
          pixelSize: widget.pixelSize,
        );
      case PixelToastStyle.minimal:
        return PixelMinimalBorderPainter(
          backgroundColor: _backgroundColor,
          borderColor: _borderColor,
          pixelSize: widget.pixelSize,
          accentColor: widget.showAccentBar ? _primaryColor : null,
        );
      case PixelToastStyle.simple:
        // Simple style doesn't use a painter
        return PixelMinimalBorderPainter(
          backgroundColor: Colors.transparent,
          borderColor: Colors.transparent,
          pixelSize: widget.pixelSize,
        );
    }
  }
}

/// Painter for pixel-art close button (X).
class _PixelCloseButtonPainter extends CustomPainter {
  final Color color;
  final double pixelSize;

  _PixelCloseButtonPainter({
    required this.color,
    required this.pixelSize,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final p = pixelSize;

    // X pattern (4x4 pixels)
    // .X..X.
    // ..XX..
    // ..XX..
    // .X..X.
    void drawPixel(double x, double y) {
      canvas.drawRect(Rect.fromLTWH(x, y, p, p), paint);
    }

    final cx = size.width / 2;
    final cy = size.height / 2;

    // Top-left to bottom-right diagonal
    drawPixel(cx - p * 1.5, cy - p * 1.5);
    drawPixel(cx - p * 0.5, cy - p * 0.5);
    drawPixel(cx + p * 0.5, cy + p * 0.5);
    drawPixel(cx + p * 1.5, cy + p * 1.5);

    // Top-right to bottom-left diagonal
    drawPixel(cx + p * 1.5, cy - p * 1.5);
    drawPixel(cx + p * 0.5, cy - p * 0.5);
    drawPixel(cx - p * 0.5, cy + p * 0.5);
    drawPixel(cx - p * 1.5, cy + p * 1.5);
  }

  @override
  bool shouldRepaint(covariant _PixelCloseButtonPainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.pixelSize != pixelSize;
  }
}
