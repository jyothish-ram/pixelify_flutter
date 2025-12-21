/// Pixel Toast - Retro game UI style toasts with stepped corners.
///
/// This module provides pixel-art styled toast notifications compatible with
/// the PixelTheme system in pixelify_flutter.
///
/// Usage:
/// ```dart
/// // Wrap your app (optional, for global config)
/// PixelToastificationWrapper(
///   config: PixelToastConfig(
///     alignment: Alignment.topRight,
///     autoCloseDuration: Duration(seconds: 4),
///   ),
///   child: MaterialApp(...),
/// )
///
/// // Show toasts anywhere
/// pixelToastification.show(
///   context: context,
///   type: PixelToastType.success,
///   title: 'Quest Complete',
///   description: 'You earned 100 gold!',
/// );
///
/// // Or use context extension
/// context.showPixelToastSuccess(
///   title: 'Level Up!',
///   description: 'You reached level 10.',
/// );
/// ```
library pixel_toast;

export 'pixel_toast.dart';
export 'pixel_toast_type.dart';
export 'pixel_toast_style.dart';
export 'pixel_toast_painters.dart';
export 'pixel_toast_progress.dart';
export 'pixel_toast_icon.dart';
export 'pixel_toastification.dart';
