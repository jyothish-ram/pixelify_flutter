import 'package:flutter/material.dart';

/// Global PixelTheme for consistent styling across widgets and effects.
/// Wrap your root widget with PixelTheme to customize accent color, scale,
/// fonts, or shader usage.
///
/// {@tool snippet}
/// Basic usage with custom font:
/// ```dart
/// PixelTheme(
///   fontFamily: 'Retro86',
///   textColor: Colors.white,
///   child: MaterialApp(...),
/// )
/// ```
/// {@end-tool}
class PixelTheme extends InheritedWidget {
  final Color accentColor;
  final double pixelScale;
  final bool enableShaders;

  /// The default font family for pixel widgets.
  /// Common pixel fonts: 'PressStart2P', 'VT323', 'Retro86', 'PixelMplus10'
  final String? fontFamily;

  /// Default text color for pixel widgets.
  final Color textColor;

  /// Default font size for pixel widgets.
  final double fontSize;

  /// Font weight for pixel text.
  final FontWeight fontWeight;

  /// Text shadows for pixel text (retro shadow effect).
  final List<Shadow>? textShadows;

  const PixelTheme({
    super.key,
    required Widget child,
    this.accentColor = Colors.cyan,
    this.pixelScale = 1.0,
    this.enableShaders = true,
    this.fontFamily,
    this.textColor = Colors.white,
    this.fontSize = 12.0,
    this.fontWeight = FontWeight.normal,
    this.textShadows,
  }) : super(child: child);

  /// Get the nearest PixelTheme from the widget tree.
  /// Returns a default theme if none is found.
  static PixelTheme of(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<PixelTheme>() ??
        const PixelTheme(child: SizedBox.shrink());
  }

  /// Try to get a PixelTheme from context, returns null if not found.
  static PixelTheme? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<PixelTheme>();
  }

  /// Get a TextStyle based on the theme settings.
  /// Can be overridden with custom parameters.
  TextStyle textStyle({
    double? fontSize,
    Color? color,
    FontWeight? fontWeight,
    String? fontFamily,
    List<Shadow>? shadows,
  }) {
    return TextStyle(
      fontFamily: fontFamily ?? this.fontFamily,
      fontSize: fontSize ?? this.fontSize,
      color: color ?? textColor,
      fontWeight: fontWeight ?? this.fontWeight,
      shadows: shadows ?? textShadows,
    );
  }

  @override
  bool updateShouldNotify(PixelTheme oldWidget) {
    return accentColor != oldWidget.accentColor ||
        pixelScale != oldWidget.pixelScale ||
        enableShaders != oldWidget.enableShaders ||
        fontFamily != oldWidget.fontFamily ||
        textColor != oldWidget.textColor ||
        fontSize != oldWidget.fontSize ||
        fontWeight != oldWidget.fontWeight ||
        textShadows != oldWidget.textShadows;
  }
}

/// Extension to easily get pixel theme text style from context.
extension PixelThemeContext on BuildContext {
  /// Get the pixel theme's text style.
  /// Usage: `context.pixelTextStyle(fontSize: 14)`
  TextStyle pixelTextStyle({
    double? fontSize,
    Color? color,
    FontWeight? fontWeight,
    String? fontFamily,
    List<Shadow>? shadows,
  }) {
    return PixelTheme.of(this).textStyle(
      fontSize: fontSize,
      color: color,
      fontWeight: fontWeight,
      fontFamily: fontFamily,
      shadows: shadows,
    );
  }
}
