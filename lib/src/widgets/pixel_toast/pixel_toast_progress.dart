import 'package:flutter/material.dart';

/// Pixel-style progress bar for toast auto-close indication.
/// Uses segmented pixel design matching the retro aesthetic.
class PixelToastProgressBar extends StatelessWidget {
  /// Current progress value from 0.0 to 1.0.
  final double progress;

  /// Color of the filled progress segments.
  final Color fillColor;

  /// Background color for unfilled segments.
  final Color backgroundColor;

  /// Size of each pixel segment.
  final double pixelSize;

  /// Height of the progress bar (in pixel units).
  final int heightInPixels;

  /// Whether to show segmented style or smooth.
  final bool segmented;

  /// Gap between segments (only for segmented style).
  final double segmentGap;

  const PixelToastProgressBar({
    super.key,
    required this.progress,
    this.fillColor = Colors.cyan,
    this.backgroundColor = const Color(0xFF1A1C24),
    this.pixelSize = 2.0,
    this.heightInPixels = 2,
    this.segmented = true,
    this.segmentGap = 1.0,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: pixelSize * heightInPixels,
      child: CustomPaint(
        painter: _PixelProgressPainter(
          progress: progress.clamp(0.0, 1.0),
          fillColor: fillColor,
          backgroundColor: backgroundColor,
          pixelSize: pixelSize,
          segmented: segmented,
          segmentGap: segmentGap,
        ),
        size: Size.infinite,
      ),
    );
  }
}

class _PixelProgressPainter extends CustomPainter {
  final double progress;
  final Color fillColor;
  final Color backgroundColor;
  final double pixelSize;
  final bool segmented;
  final double segmentGap;

  _PixelProgressPainter({
    required this.progress,
    required this.fillColor,
    required this.backgroundColor,
    required this.pixelSize,
    required this.segmented,
    required this.segmentGap,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;

    // Draw background
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h),
      Paint()..color = backgroundColor,
    );

    if (progress <= 0) return;

    if (segmented) {
      // Calculate number of segments
      final segmentWidth = pixelSize * 2;
      final totalSegmentWidth = segmentWidth + segmentGap;
      final numSegments = (w / totalSegmentWidth).floor();
      final filledSegments = (numSegments * progress).ceil();

      final fillPaint = Paint()..color = fillColor;

      for (int i = 0; i < filledSegments; i++) {
        final x = i * totalSegmentWidth;
        if (x + segmentWidth <= w) {
          canvas.drawRect(
            Rect.fromLTWH(x, 0, segmentWidth, h),
            fillPaint,
          );
        }
      }
    } else {
      // Smooth progress bar
      canvas.drawRect(
        Rect.fromLTWH(0, 0, w * progress, h),
        Paint()..color = fillColor,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _PixelProgressPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.fillColor != fillColor ||
        oldDelegate.backgroundColor != backgroundColor ||
        oldDelegate.segmented != segmented;
  }
}

/// Animated pixel progress bar that counts down automatically.
class AnimatedPixelToastProgress extends StatefulWidget {
  /// Total duration for the progress animation.
  final Duration duration;

  /// Called when progress completes.
  final VoidCallback? onComplete;

  /// Color of the filled progress segments.
  final Color fillColor;

  /// Background color for unfilled segments.
  final Color backgroundColor;

  /// Size of each pixel segment.
  final double pixelSize;

  /// Whether the timer should be paused.
  final bool isPaused;

  /// Whether to animate from full to empty (true) or empty to full (false).
  final bool countdown;

  const AnimatedPixelToastProgress({
    super.key,
    required this.duration,
    this.onComplete,
    this.fillColor = Colors.cyan,
    this.backgroundColor = const Color(0xFF1A1C24),
    this.pixelSize = 2.0,
    this.isPaused = false,
    this.countdown = true,
  });

  @override
  State<AnimatedPixelToastProgress> createState() => _AnimatedPixelToastProgressState();
}

class _AnimatedPixelToastProgressState extends State<AnimatedPixelToastProgress>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
    );

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        widget.onComplete?.call();
      }
    });

    if (!widget.isPaused) {
      _controller.forward();
    }
  }

  @override
  void didUpdateWidget(AnimatedPixelToastProgress oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isPaused != oldWidget.isPaused) {
      if (widget.isPaused) {
        _controller.stop();
      } else {
        _controller.forward();
      }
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
      animation: _controller,
      builder: (context, child) {
        final progress = widget.countdown
            ? 1.0 - _controller.value
            : _controller.value;
        return PixelToastProgressBar(
          progress: progress,
          fillColor: widget.fillColor,
          backgroundColor: widget.backgroundColor,
          pixelSize: widget.pixelSize,
        );
      },
    );
  }
}
