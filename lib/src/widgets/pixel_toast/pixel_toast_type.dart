import 'package:flutter/material.dart';

/// Toast type for pixel-style notifications.
/// Each type has a default color and icon.
enum PixelToastType {
  info,
  success,
  warning,
  error,
  custom,
}

/// Extension to provide colors and icons for each toast type.
extension PixelToastTypeExtension on PixelToastType {
  /// Default color for each toast type (retro game palette).
  Color get defaultColor {
    switch (this) {
      case PixelToastType.info:
        return const Color(0xFF47AFFF); // Cyan blue
      case PixelToastType.success:
        return const Color(0xFF32BC32); // Bright green
      case PixelToastType.warning:
        return const Color(0xFFFFB600); // Amber/Gold
      case PixelToastType.error:
        return const Color(0xFFFF3A30); // Red
      case PixelToastType.custom:
        return const Color(0xFF8A8E9E); // Gray
    }
  }

  /// Darker variant for backgrounds.
  Color get darkColor {
    switch (this) {
      case PixelToastType.info:
        return const Color(0xFF1A3A5C);
      case PixelToastType.success:
        return const Color(0xFF1A4A1A);
      case PixelToastType.warning:
        return const Color(0xFF4A3A00);
      case PixelToastType.error:
        return const Color(0xFF4A1A1A);
      case PixelToastType.custom:
        return const Color(0xFF2A2D3A);
    }
  }

  /// Default icon for each toast type (using Material icons that look good pixelated).
  IconData get defaultIcon {
    switch (this) {
      case PixelToastType.info:
        return Icons.info_outline;
      case PixelToastType.success:
        return Icons.check_circle_outline;
      case PixelToastType.warning:
        return Icons.warning_amber_rounded;
      case PixelToastType.error:
        return Icons.error_outline;
      case PixelToastType.custom:
        return Icons.notifications_outlined;
    }
  }
}
