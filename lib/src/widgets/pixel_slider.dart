import 'package:flutter/material.dart';

/// PixelSlider: slider with pixel segmented track and pixel handle.
/// Supports smooth or stepped value changes, color and size customization.
class PixelSlider extends StatefulWidget {
  final double value;
  final ValueChanged<double> onChanged;
  final Color activeColor;
  final Color inactiveColor;
  final double segmentWidth; // width of each pixel segment
  final int? divisions; // for stepped slider, null for smooth
  final double height;
  final double handleSize;

  const PixelSlider({
    Key? key,
    required this.value,
    required this.onChanged,
    this.activeColor = Colors.cyanAccent,
    this.inactiveColor = Colors.grey,
    this.segmentWidth = 6.0,
    this.divisions,
    this.height = 12,
    this.handleSize = 20,
  }) : super(key: key);

  @override
  _PixelSliderState createState() => _PixelSliderState();
}

class _PixelSliderState extends State<PixelSlider> {
  late double _localValue;

  @override
  void initState() {
    super.initState();
    _localValue = widget.value;
  }

  @override
  void didUpdateWidget(PixelSlider oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != _localValue) {
      _localValue = widget.value;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onHorizontalDragUpdate: (details) {
        final box = context.findRenderObject() as RenderBox;
        final localPosition = box.globalToLocal(details.globalPosition);
        double percent = (localPosition.dx / box.size.width).clamp(0.0, 1.0);
        if (widget.divisions != null) {
          int div = widget.divisions!;
          percent = (percent * div).round() / div;
        }
        setState(() {
          _localValue = percent;
        });
        widget.onChanged(_localValue);
      },
      onTapDown: (details) {
        final box = context.findRenderObject() as RenderBox;
        final localPosition = box.globalToLocal(details.globalPosition);
        double percent = (localPosition.dx / box.size.width).clamp(0.0, 1.0);
        if (widget.divisions != null) {
          int div = widget.divisions!;
          percent = (percent * div).round() / div;
        }
        setState(() {
          _localValue = percent;
        });
        widget.onChanged(_localValue);
      },
      child: SizedBox(
        height: widget.height,
        child: CustomPaint(
          painter: _PixelSliderPainter(
            value: _localValue,
            activeColor: widget.activeColor,
            inactiveColor: widget.inactiveColor,
            segmentWidth: widget.segmentWidth,
            divisions: widget.divisions,
            height: widget.height,
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final handleX = constraints.maxWidth * _localValue - widget.handleSize / 2;
              return Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    left: handleX.clamp(0.0, constraints.maxWidth - widget.handleSize),
                    top: (widget.height - widget.handleSize) / 2,
                    child: _PixelHandle(size: widget.handleSize, color: widget.activeColor),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _PixelSliderPainter extends CustomPainter {
  final double value;
  final Color activeColor;
  final Color inactiveColor;
  final double segmentWidth;
  final int? divisions;
  final double height;

  _PixelSliderPainter({
    required this.value,
    required this.activeColor,
    required this.inactiveColor,
    required this.segmentWidth,
    this.divisions,
    required this.height,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;

    // Draw inactive segments
    int segmentCount = (size.width / segmentWidth).floor();

    // If divisions is set, clamp segments to divisions count
    if (divisions != null) {
      segmentCount = divisions!;
    }

    final segmentHeight = height;
    // final steps = segmentCount;

    for (int i = 0; i < segmentCount; i++) {
      final segmentLeft = i * segmentWidth;
      paint.color = (i / (segmentCount - 1) <= value) ? activeColor : inactiveColor;
      canvas.drawRect(Rect.fromLTWH(segmentLeft, 0, segmentWidth - 1, segmentHeight), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _PixelSliderPainter oldDelegate) {
    return oldDelegate.value != value ||
        oldDelegate.activeColor != activeColor ||
        oldDelegate.inactiveColor != inactiveColor;
  }
}

class _PixelHandle extends StatelessWidget {
  final double size;
  final Color color;

  const _PixelHandle({Key? key, required this.size, required this.color}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.zero,
        boxShadow: [
          BoxShadow(
            color: Colors.black87,
            offset: const Offset(2, 2),
            blurRadius: 0,
          ),
        ],
      ),
    );
  }
}



/// PixelBorderSlider: slider with stepped pixel border style like PixelButton
/// Has outer dark border with stepped corners and inner 3D bevel effect
class PixelBorderSlider extends StatefulWidget {
  final double value;
  final ValueChanged<double> onChanged;
  final Color activeColor;
  final Color inactiveColor;
  final Color borderColor;
  final int? divisions;
  final double height;
  final double pixelSize;

  const PixelBorderSlider({
    Key? key,
    required this.value,
    required this.onChanged,
    this.activeColor = Colors.cyanAccent,
    this.inactiveColor = const Color(0xFF2A2D3A),
    this.borderColor = Colors.cyanAccent,
    this.divisions,
    this.height = 24,
    this.pixelSize = 2.0,
  }) : super(key: key);

  @override
  _PixelBorderSliderState createState() => _PixelBorderSliderState();
}

class _PixelBorderSliderState extends State<PixelBorderSlider> {
  late double _localValue;

  @override
  void initState() {
    super.initState();
    _localValue = widget.value;
  }

  @override
  void didUpdateWidget(PixelBorderSlider oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != _localValue) {
      _localValue = widget.value;
    }
  }

  Color get _borderLight {
    final hsl = HSLColor.fromColor(widget.inactiveColor);
    return hsl.withLightness((hsl.lightness + 0.15).clamp(0.0, 1.0)).toColor();
  }

  Color get _borderShadow {
    final hsl = HSLColor.fromColor(widget.inactiveColor);
    return hsl.withLightness((hsl.lightness - 0.15).clamp(0.0, 1.0)).toColor();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onHorizontalDragUpdate: (details) {
        final box = context.findRenderObject() as RenderBox;
        final localPosition = box.globalToLocal(details.globalPosition);
        final p = widget.pixelSize;
        final trackStart = p * 2;
        final trackEnd = box.size.width - p * 2;
        final trackWidth = trackEnd - trackStart;
        double percent = ((localPosition.dx - trackStart) / trackWidth).clamp(0.0, 1.0);
        if (widget.divisions != null) {
          int div = widget.divisions!;
          percent = (percent * div).round() / div;
        }
        setState(() {
          _localValue = percent;
        });
        widget.onChanged(_localValue);
      },
      onTapDown: (details) {
        final box = context.findRenderObject() as RenderBox;
        final localPosition = box.globalToLocal(details.globalPosition);
        final p = widget.pixelSize;
        final trackStart = p * 2;
        final trackEnd = box.size.width - p * 2;
        final trackWidth = trackEnd - trackStart;
        double percent = ((localPosition.dx - trackStart) / trackWidth).clamp(0.0, 1.0);
        if (widget.divisions != null) {
          int div = widget.divisions!;
          percent = (percent * div).round() / div;
        }
        setState(() {
          _localValue = percent;
        });
        widget.onChanged(_localValue);
      },
      child: SizedBox(
        height: widget.height,
        child: CustomPaint(
          painter: _PixelBorderSliderPainter(
            value: _localValue,
            activeColor: widget.activeColor,
            inactiveColor: widget.inactiveColor,
            borderColor: widget.borderColor,
            borderLight: _borderLight,
            borderShadow: _borderShadow,
            pixelSize: widget.pixelSize,
            divisions: widget.divisions,
          ),
        ),
      ),
    );
  }
}

class _PixelBorderSliderPainter extends CustomPainter {
  final double value;
  final Color activeColor;
  final Color inactiveColor;
  final Color borderColor;
  final Color borderLight;
  final Color borderShadow;
  final double pixelSize;
  final int? divisions;

  _PixelBorderSliderPainter({
    required this.value,
    required this.activeColor,
    required this.inactiveColor,
    required this.borderColor,
    required this.borderLight,
    required this.borderShadow,
    required this.pixelSize,
    this.divisions,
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
    final bgPaint = Paint()..color = inactiveColor;
    canvas.drawRect(
      Rect.fromLTWH(p * 2, p * 2, w - p * 4, h - p * 4),
      bgPaint,
    );

    // === Active fill (progress) ===
    final trackInnerWidth = w - p * 4;
    final activeWidth = trackInnerWidth * value;
    if (activeWidth > 0) {
      final activePaint = Paint()..color = activeColor;
      canvas.drawRect(
        Rect.fromLTWH(p * 2, p * 2, activeWidth, h - p * 4),
        activePaint,
      );
    }

    // === Draw segments if divisions set ===
    if (divisions != null && divisions! > 1) {
      final segmentPaint = Paint()..color = borderShadow;
      final segmentWidth = trackInnerWidth / divisions!;
      for (int i = 1; i < divisions!; i++) {
        final x = p * 2 + i * segmentWidth;
        canvas.drawRect(
          Rect.fromLTWH(x - 1, p * 2, 2, h - p * 4),
          segmentPaint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _PixelBorderSliderPainter oldDelegate) {
    return oldDelegate.value != value ||
        oldDelegate.activeColor != activeColor ||
        oldDelegate.inactiveColor != inactiveColor ||
        oldDelegate.borderColor != borderColor;
  }
}

/// PixelVerticalSlider: vertical slider with pixel border style
class PixelVerticalSlider extends StatefulWidget {
  final double value;
  final ValueChanged<double> onChanged;
  final Color activeColor;
  final Color inactiveColor;
  final Color borderColor;
  final int? divisions;
  final double width;
  final double pixelSize;

  const PixelVerticalSlider({
    Key? key,
    required this.value,
    required this.onChanged,
    this.activeColor = Colors.cyanAccent,
    this.inactiveColor = const Color(0xFF2A2D3A),
    this.borderColor = Colors.cyanAccent,
    this.divisions,
    this.width = 24,
    this.pixelSize = 2.0,
  }) : super(key: key);

  @override
  _PixelVerticalSliderState createState() => _PixelVerticalSliderState();
}

class _PixelVerticalSliderState extends State<PixelVerticalSlider> {
  late double _localValue;

  @override
  void initState() {
    super.initState();
    _localValue = widget.value;
  }

  @override
  void didUpdateWidget(PixelVerticalSlider oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != _localValue) {
      _localValue = widget.value;
    }
  }

  Color get _borderLight {
    final hsl = HSLColor.fromColor(widget.inactiveColor);
    return hsl.withLightness((hsl.lightness + 0.15).clamp(0.0, 1.0)).toColor();
  }

  Color get _borderShadow {
    final hsl = HSLColor.fromColor(widget.inactiveColor);
    return hsl.withLightness((hsl.lightness - 0.15).clamp(0.0, 1.0)).toColor();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onVerticalDragUpdate: (details) {
        final box = context.findRenderObject() as RenderBox;
        final localPosition = box.globalToLocal(details.globalPosition);
        final p = widget.pixelSize;
        final trackStart = p * 2;
        final trackEnd = box.size.height - p * 2;
        final trackHeight = trackEnd - trackStart;
        // Invert: top = 1.0, bottom = 0.0
        double percent = 1.0 - ((localPosition.dy - trackStart) / trackHeight).clamp(0.0, 1.0);
        if (widget.divisions != null) {
          int div = widget.divisions!;
          percent = (percent * div).round() / div;
        }
        setState(() {
          _localValue = percent;
        });
        widget.onChanged(_localValue);
      },
      onTapDown: (details) {
        final box = context.findRenderObject() as RenderBox;
        final localPosition = box.globalToLocal(details.globalPosition);
        final p = widget.pixelSize;
        final trackStart = p * 2;
        final trackEnd = box.size.height - p * 2;
        final trackHeight = trackEnd - trackStart;
        double percent = 1.0 - ((localPosition.dy - trackStart) / trackHeight).clamp(0.0, 1.0);
        if (widget.divisions != null) {
          int div = widget.divisions!;
          percent = (percent * div).round() / div;
        }
        setState(() {
          _localValue = percent;
        });
        widget.onChanged(_localValue);
      },
      child: SizedBox(
        width: widget.width,
        child: CustomPaint(
          painter: _PixelVerticalSliderPainter(
            value: _localValue,
            activeColor: widget.activeColor,
            inactiveColor: widget.inactiveColor,
            borderColor: widget.borderColor,
            borderLight: _borderLight,
            borderShadow: _borderShadow,
            pixelSize: widget.pixelSize,
            divisions: widget.divisions,
          ),
        ),
      ),
    );
  }
}

class _PixelVerticalSliderPainter extends CustomPainter {
  final double value;
  final Color activeColor;
  final Color inactiveColor;
  final Color borderColor;
  final Color borderLight;
  final Color borderShadow;
  final double pixelSize;
  final int? divisions;

  _PixelVerticalSliderPainter({
    required this.value,
    required this.activeColor,
    required this.inactiveColor,
    required this.borderColor,
    required this.borderLight,
    required this.borderShadow,
    required this.pixelSize,
    this.divisions,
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
    final bgPaint = Paint()..color = inactiveColor;
    canvas.drawRect(
      Rect.fromLTWH(p * 2, p * 2, w - p * 4, h - p * 4),
      bgPaint,
    );

    // === Active fill (progress from bottom) ===
    final trackInnerHeight = h - p * 4;
    final activeHeight = trackInnerHeight * value;
    if (activeHeight > 0) {
      final activePaint = Paint()..color = activeColor;
      canvas.drawRect(
        Rect.fromLTWH(p * 2, h - p * 2 - activeHeight, w - p * 4, activeHeight),
        activePaint,
      );
    }

    // === Draw segments if divisions set ===
    if (divisions != null && divisions! > 1) {
      final segmentPaint = Paint()..color = borderShadow;
      final segmentHeight = trackInnerHeight / divisions!;
      for (int i = 1; i < divisions!; i++) {
        final y = p * 2 + i * segmentHeight;
        canvas.drawRect(
          Rect.fromLTWH(p * 2, y - 1, w - p * 4, 2),
          segmentPaint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _PixelVerticalSliderPainter oldDelegate) {
    return oldDelegate.value != value ||
        oldDelegate.activeColor != activeColor ||
        oldDelegate.inactiveColor != inactiveColor ||
        oldDelegate.borderColor != borderColor;
  }
}

// usage

// class MyRetroUI extends StatefulWidget {
//   @override
//   State<MyRetroUI> createState() => _MyRetroUIState();
// }

// class _MyRetroUIState extends State<MyRetroUI> {
//   double sliderValue = 0.4;
//   bool toggleValue = true;

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.black,
//       body: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             PixelSlider(
//               value: sliderValue,
//               onChanged: (v) => setState(() => sliderValue = v),
//               divisions: 10,
//               activeColor: Colors.cyanAccent,
//               inactiveColor: Colors.grey.shade700,
//             ),
//             const SizedBox(height: 50),
//             PixelToggle(
//               value: toggleValue,
//               onChanged: (v) => setState(() => toggleValue = v),
//               blinking: true,
//             ),
//             const SizedBox(height: 20),
//             PixelToggle(
//               value: toggleValue,
//               onChanged: (v) => setState(() => toggleValue = v),
//               flipAnimation: true,
//               onColor: Colors.deepPurpleAccent,
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

