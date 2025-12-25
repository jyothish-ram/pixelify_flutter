import 'dart:async';
import 'package:flutter/material.dart';
import 'pixel_toast.dart';
import 'pixel_toast_type.dart';
import 'pixel_toast_style.dart';

/// Configuration for pixel toasts.
class PixelToastConfig {
  /// Default alignment for toasts.
  final Alignment alignment;

  /// Default width for toasts.
  final double width;

  /// Duration for auto-close.
  final Duration autoCloseDuration;

  /// Animation duration for show/hide.
  final Duration animationDuration;

  /// Maximum number of toasts visible at once.
  final int maxToasts;

  /// Margin between toasts.
  final double toastMargin;

  /// Margin from screen edges.
  final EdgeInsets screenMargin;

  const PixelToastConfig({
    this.alignment = Alignment.topRight,
    this.width = 320,
    this.autoCloseDuration = const Duration(seconds: 4),
    this.animationDuration = const Duration(milliseconds: 300),
    this.maxToasts = 5,
    this.toastMargin = 8,
    this.screenMargin = const EdgeInsets.all(16),
  });
}

/// Item representing a single toast in the queue.
class PixelToastItem {
  final String id;
  final Widget toast;
  final Duration? autoCloseDuration;
  final VoidCallback? onDismiss;
  Timer? _timer;
  bool _isPaused = false;
  Duration? _remainingDuration;

  PixelToastItem({
    required this.id,
    required this.toast,
    this.autoCloseDuration,
    this.onDismiss,
  });

  void startTimer(VoidCallback onComplete) {
    if (autoCloseDuration == null) return;
    _remainingDuration = autoCloseDuration;
    _timer = Timer(_remainingDuration!, onComplete);
  }

  void pauseTimer() {
    if (_timer != null && _timer!.isActive) {
      _isPaused = true;
      _timer!.cancel();
    }
  }

  void resumeTimer(VoidCallback onComplete) {
    if (_isPaused && _remainingDuration != null) {
      _isPaused = false;
      _timer = Timer(_remainingDuration!, onComplete);
    }
  }

  void cancelTimer() {
    _timer?.cancel();
    _timer = null;
  }
}

/// Singleton manager for pixel toasts.
///
/// Usage:
/// ```dart
/// // Wrap your app
/// PixelToastificationWrapper(
///   child: MaterialApp(...),
/// )
///
/// // Show toasts anywhere
/// pixelToastification.show(
///   context: context,
///   type: PixelToastType.success,
///   title: 'Success!',
///   description: 'Operation completed.',
/// );
/// ```
class PixelToastification {
  static final PixelToastification _instance = PixelToastification._internal();
  factory PixelToastification() => _instance;
  PixelToastification._internal();

  final List<PixelToastItem> _items = [];
  final _itemsNotifier = ValueNotifier<List<PixelToastItem>>([]);
  OverlayEntry? _overlayEntry;
  PixelToastConfig _config = const PixelToastConfig();

  /// Get current items (for overlay builder).
  ValueNotifier<List<PixelToastItem>> get itemsNotifier => _itemsNotifier;

  /// Update the global configuration.
  void configure(PixelToastConfig config) {
    _config = config;
  }

  /// Show a pixel toast.
  PixelToastItem show({
    required BuildContext context,
    PixelToastType type = PixelToastType.info,
    PixelToastStyle style = PixelToastStyle.stepped,
    String? title,
    String? description,
    Widget? child,
    IconData? icon,
    bool showIcon = true,
    bool showCloseButton = true,
    VoidCallback? onTap,
    VoidCallback? onDismiss,
    Duration? autoCloseDuration,
    double? width,
    double pixelSize = 2.0,
    Color? backgroundColor,
    Color? borderColor,
    Color? primaryColor,
    bool showScanlines = false,
    bool showProgressBar = true,
    bool showAccentBar = true,
    bool pauseOnHover = true,
  }) {
    final effectiveDuration = autoCloseDuration ?? _config.autoCloseDuration;
    final id = DateTime.now().millisecondsSinceEpoch.toString();

    late PixelToastItem item;

    final toast = _PixelToastWrapper(
      id: id,
      pauseOnHover: pauseOnHover,
      onPauseChanged: (paused) {
        if (paused) {
          item.pauseTimer();
        } else {
          item.resumeTimer(() => dismiss(item));
        }
      },
      child: PixelToast(
        type: type,
        style: style,
        title: title,
        description: description,
        icon: icon,
        showIcon: showIcon,
        showCloseButton: showCloseButton,
        onClose: () => dismiss(item),
        onTap: onTap,
        width: width ?? _config.width,
        pixelSize: pixelSize,
        backgroundColor: backgroundColor,
        borderColor: borderColor,
        primaryColor: primaryColor,
        showScanlines: showScanlines,
        showProgressBar: showProgressBar,
        autoCloseDuration: showProgressBar ? effectiveDuration : null,
        showAccentBar: showAccentBar,
        child: child,
      ),
    );

    item = PixelToastItem(
      id: id,
      toast: toast,
      autoCloseDuration: effectiveDuration,
      onDismiss: onDismiss,
    );

    _items.insert(0, item);

    // Remove oldest if exceeds max
    while (_items.length > _config.maxToasts) {
      final removed = _items.removeLast();
      removed.cancelTimer();
      removed.onDismiss?.call();
    }

    _itemsNotifier.value = List.from(_items);

    // Start auto-close timer
    item.startTimer(() => dismiss(item));

    // Ensure overlay is showing
    _ensureOverlay(context);

    return item;
  }

  /// Show a custom toast widget.
  PixelToastItem showCustom({
    required BuildContext context,
    required Widget toast,
    Duration? autoCloseDuration,
    VoidCallback? onDismiss,
  }) {
    final id = DateTime.now().millisecondsSinceEpoch.toString();
    final effectiveDuration = autoCloseDuration ?? _config.autoCloseDuration;

    final item = PixelToastItem(
      id: id,
      toast: toast,
      autoCloseDuration: effectiveDuration,
      onDismiss: onDismiss,
    );

    _items.insert(0, item);

    while (_items.length > _config.maxToasts) {
      final removed = _items.removeLast();
      removed.cancelTimer();
      removed.onDismiss?.call();
    }

    _itemsNotifier.value = List.from(_items);
    item.startTimer(() => dismiss(item));
    _ensureOverlay(context);

    return item;
  }

  /// Dismiss a specific toast.
  void dismiss(PixelToastItem item) {
    item.cancelTimer();
    _items.removeWhere((i) => i.id == item.id);
    _itemsNotifier.value = List.from(_items);
    item.onDismiss?.call();

    if (_items.isEmpty) {
      _removeOverlay();
    }
  }

  /// Dismiss toast by ID.
  void dismissById(String id) {
    final item = _items.firstWhere(
      (i) => i.id == id,
      orElse: () => throw StateError('Toast not found'),
    );
    dismiss(item);
  }

  /// Dismiss all toasts.
  void dismissAll() {
    for (final item in _items) {
      item.cancelTimer();
      item.onDismiss?.call();
    }
    _items.clear();
    _itemsNotifier.value = [];
    _removeOverlay();
  }

  void _ensureOverlay(BuildContext context) {
    if (_overlayEntry != null) return;

    _overlayEntry = OverlayEntry(
      builder: (context) => _PixelToastOverlay(
        config: _config,
        itemsNotifier: _itemsNotifier,
        onDismiss: dismiss,
      ),
    );

    Overlay.of(context).insert(_overlayEntry!);
  }

  void _removeOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }
}

/// Global instance for easy access.
final pixelToastification = PixelToastification();

/// Wrapper widget that provides the overlay.
class PixelToastificationWrapper extends StatefulWidget {
  final Widget child;
  final PixelToastConfig? config;

  const PixelToastificationWrapper({
    super.key,
    required this.child,
    this.config,
  });

  @override
  State<PixelToastificationWrapper> createState() => _PixelToastificationWrapperState();
}

class _PixelToastificationWrapperState extends State<PixelToastificationWrapper> {
  @override
  void initState() {
    super.initState();
    if (widget.config != null) {
      pixelToastification.configure(widget.config!);
    }
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}

/// Internal overlay widget for displaying toasts.
class _PixelToastOverlay extends StatelessWidget {
  final PixelToastConfig config;
  final ValueNotifier<List<PixelToastItem>> itemsNotifier;
  final void Function(PixelToastItem) onDismiss;

  const _PixelToastOverlay({
    required this.config,
    required this.itemsNotifier,
    required this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<List<PixelToastItem>>(
      valueListenable: itemsNotifier,
      builder: (context, items, _) {
        if (items.isEmpty) return const SizedBox.shrink();

        return Positioned(
          top: config.alignment.y <= 0 ? config.screenMargin.top : null,
          bottom: config.alignment.y > 0 ? config.screenMargin.bottom : null,
          left: config.alignment.x <= 0 ? config.screenMargin.left : null,
          right: config.alignment.x >= 0 ? config.screenMargin.right : null,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: config.alignment.x < 0
                ? CrossAxisAlignment.start
                : config.alignment.x > 0
                    ? CrossAxisAlignment.end
                    : CrossAxisAlignment.center,
            children: items.map((item) {
              return Padding(
                padding: EdgeInsets.only(bottom: config.toastMargin),
                child: _AnimatedToastEntry(
                  key: ValueKey(item.id),
                  animationDuration: config.animationDuration,
                  alignment: config.alignment,
                  child: item.toast,
                ),
              );
            }).toList(),
          ),
        );
      },
    );
  }
}

/// Animated wrapper for toast entry/exit.
class _AnimatedToastEntry extends StatefulWidget {
  final Widget child;
  final Duration animationDuration;
  final Alignment alignment;

  const _AnimatedToastEntry({
    super.key,
    required this.child,
    required this.animationDuration,
    required this.alignment,
  });

  @override
  State<_AnimatedToastEntry> createState() => _AnimatedToastEntryState();
}

class _AnimatedToastEntryState extends State<_AnimatedToastEntry>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.animationDuration,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );

    // Slide from the direction of alignment
    final slideBegin = Offset(
      widget.alignment.x > 0 ? 0.3 : widget.alignment.x < 0 ? -0.3 : 0,
      widget.alignment.y < 0 ? -0.3 : 0.3,
    );

    _slideAnimation = Tween<Offset>(begin: slideBegin, end: Offset.zero).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: SlideTransition(
        position: _slideAnimation,
        child: widget.child,
      ),
    );
  }
}

/// Wrapper to handle hover pause functionality.
class _PixelToastWrapper extends StatefulWidget {
  final String id;
  final Widget child;
  final bool pauseOnHover;
  final ValueChanged<bool> onPauseChanged;

  const _PixelToastWrapper({
    required this.id,
    required this.child,
    required this.pauseOnHover,
    required this.onPauseChanged,
  });

  @override
  State<_PixelToastWrapper> createState() => _PixelToastWrapperState();
}

class _PixelToastWrapperState extends State<_PixelToastWrapper> {
  @override
  Widget build(BuildContext context) {
    if (!widget.pauseOnHover) return widget.child;

    return MouseRegion(
      onEnter: (_) => widget.onPauseChanged(true),
      onExit: (_) => widget.onPauseChanged(false),
      child: widget.child,
    );
  }
}

/// Extension methods for easy toast showing.
extension PixelToastificationContext on BuildContext {
  /// Show an info toast.
  PixelToastItem showPixelToastInfo({
    String? title,
    String? description,
    PixelToastStyle style = PixelToastStyle.stepped,
  }) {
    return pixelToastification.show(
      context: this,
      type: PixelToastType.info,
      style: style,
      title: title,
      description: description,
    );
  }

  /// Show a success toast.
  PixelToastItem showPixelToastSuccess({
    String? title,
    String? description,
    PixelToastStyle style = PixelToastStyle.stepped,
  }) {
    return pixelToastification.show(
      context: this,
      type: PixelToastType.success,
      style: style,
      title: title,
      description: description,
    );
  }

  /// Show a warning toast.
  PixelToastItem showPixelToastWarning({
    String? title,
    String? description,
    PixelToastStyle style = PixelToastStyle.stepped,
  }) {
    return pixelToastification.show(
      context: this,
      type: PixelToastType.warning,
      style: style,
      title: title,
      description: description,
    );
  }

  /// Show an error toast.
  PixelToastItem showPixelToastError({
    String? title,
    String? description,
    PixelToastStyle style = PixelToastStyle.stepped,
  }) {
    return pixelToastification.show(
      context: this,
      type: PixelToastType.error,
      style: style,
      title: title,
      description: description,
    );
  }
}
