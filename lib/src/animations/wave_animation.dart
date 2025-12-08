import 'dart:math';

import 'package:flutter/material.dart';
import 'package:pixelify_flutter/src/utils/pixel_animation_params.dart';

/// Direction for wave animation movement
enum WaveDirection { horizontal, vertical, diagonal }

/// WaveAnimation: creates a smooth wave-like motion effect.
/// Features include:
/// - Duration and curve for smooth wave transitions
/// - Looping and reversal control
/// - Amplitude control for wave height
/// - Frequency control for wave density
/// - Phase offset for staggered start timing
/// - Direction control (horizontal, vertical, diagonal)
class WaveAnimation extends StatefulWidget {
  final Widget child;
  final Duration duration;
  final bool loop;
  final bool reverse;
  final Curve curve;
  final double phaseOffset;
  final double amplitude;
  final double frequency;
  final WaveDirection direction;

  const WaveAnimation({
    super.key,
    required this.child,
    this.duration = const Duration(milliseconds: 1000),
    this.loop = true,
    this.reverse = false,
    this.curve = Curves.easeInOut,
    this.phaseOffset = 0.0,
    this.amplitude = 10.0,
    this.frequency = 1.0,
    this.direction = WaveDirection.vertical,
  });

  @override
  State<WaveAnimation> createState() => _WaveAnimationState();
}

class _WaveAnimationState extends State<WaveAnimation> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _animation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(vsync: this, duration: widget.duration);

    final curved = CurvedAnimation(parent: _controller, curve: widget.curve);

    _animation = Tween<double>(begin: 0.0, end: 1.0).animate(curved)
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          if (!widget.loop) {
            _controller.stop();
          } else if (widget.reverse) {
            _controller.reverse();
          } else {
            _controller.forward(from: 0.0);
          }
        } else if (status == AnimationStatus.dismissed && widget.loop && widget.reverse) {
          _controller.forward();
        }
      });

    _controller.forward(from: widget.phaseOffset);
  }

  Offset _calculateOffset(double t) {
    final waveValue = sin(2 * pi * widget.frequency * t) * widget.amplitude;

    switch (widget.direction) {
      case WaveDirection.horizontal:
        return Offset(waveValue, 0);
      case WaveDirection.vertical:
        return Offset(0, waveValue);
      case WaveDirection.diagonal:
        return Offset(waveValue * 0.7, waveValue * 0.7);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      child: widget.child,
      builder: (context, child) {
        final offset = _calculateOffset(_animation.value);
        return Transform.translate(
          offset: offset,
          child: child,
        );
      },
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}


class WaveAnimationParams extends PixelAnimationParams {
  final Duration duration;
  final bool loop;
  final bool reverse;
  final Curve curve;
  final double phaseOffset;
  final double amplitude;
  final double frequency;
  final WaveDirection direction;

  const WaveAnimationParams({
    this.duration = const Duration(milliseconds: 1000),
    this.loop = true,
    this.reverse = false,
    this.curve = Curves.easeInOut,
    this.phaseOffset = 0.0,
    this.amplitude = 10.0,
    this.frequency = 1.0,
    this.direction = WaveDirection.vertical,
  });
}
