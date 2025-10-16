import 'package:flutter/material.dart';
import '../utils/constants.dart';
import '../utils/animation_utils.dart';

/// Success feedback widget with animation
class SuccessFeedbackWidget extends StatefulWidget {
  final String message;
  final IconData icon;
  final VoidCallback? onDismiss;
  final Duration duration;
  final Duration animationDuration;

  const SuccessFeedbackWidget({
    super.key,
    required this.message,
    this.icon = Icons.check_circle,
    this.onDismiss,
    this.duration = const Duration(seconds: 3),
    this.animationDuration = const Duration(milliseconds: 500),
  });

  @override
  State<SuccessFeedbackWidget> createState() => _SuccessFeedbackWidgetState();
}

class _SuccessFeedbackWidgetState extends State<SuccessFeedbackWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: widget.animationDuration,
      vsync: this,
    );
    _controller.forward();

    // Auto dismiss after duration
    Future.delayed(widget.duration, () {
      if (mounted) {
        widget.onDismiss?.call();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimationUtils.fadeSlideIn(
      controller: _controller,
      child: Container(
        margin: const EdgeInsets.all(AppConstants.paddingM),
        padding: const EdgeInsets.all(AppConstants.paddingM),
        decoration: BoxDecoration(
          color: AppConstants.successColor.withOpacity(0.1),
          border: Border.all(color: AppConstants.successColor),
          borderRadius: BorderRadius.circular(AppConstants.radiusM),
          boxShadow: [
            BoxShadow(
              color: AppConstants.successColor.withOpacity(0.2),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            AnimationUtils.successAnimation(
              controller: _controller,
              color: AppConstants.successColor,
              size: 32,
            ),
            const SizedBox(width: AppConstants.paddingM),
            Expanded(
              child: Text(
                widget.message,
                style: AppConstants.bodyMedium.copyWith(
                  color: AppConstants.successColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (widget.onDismiss != null)
              IconButton(
                icon: const Icon(
                  Icons.close,
                  color: AppConstants.successColor,
                  size: 20,
                ),
                onPressed: widget.onDismiss,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
          ],
        ),
      ),
    );
  }
}

/// Error feedback widget with animation
class ErrorFeedbackWidget extends StatefulWidget {
  final String message;
  final IconData icon;
  final VoidCallback? onDismiss;
  final VoidCallback? onRetry;
  final Duration duration;
  final Duration animationDuration;

  const ErrorFeedbackWidget({
    super.key,
    required this.message,
    this.icon = Icons.error,
    this.onDismiss,
    this.onRetry,
    this.duration = const Duration(seconds: 5),
    this.animationDuration = const Duration(milliseconds: 500),
  });

  @override
  State<ErrorFeedbackWidget> createState() => _ErrorFeedbackWidgetState();
}

class _ErrorFeedbackWidgetState extends State<ErrorFeedbackWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: widget.animationDuration,
      vsync: this,
    );
    _controller.forward();

    // Auto dismiss after duration
    Future.delayed(widget.duration, () {
      if (mounted) {
        widget.onDismiss?.call();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimationUtils.fadeSlideIn(
      controller: _controller,
      child: Container(
        margin: const EdgeInsets.all(AppConstants.paddingM),
        padding: const EdgeInsets.all(AppConstants.paddingM),
        decoration: BoxDecoration(
          color: AppConstants.errorColor.withOpacity(0.1),
          border: Border.all(color: AppConstants.errorColor),
          borderRadius: BorderRadius.circular(AppConstants.radiusM),
          boxShadow: [
            BoxShadow(
              color: AppConstants.errorColor.withOpacity(0.2),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                AnimationUtils.errorAnimation(
                  controller: _controller,
                  color: AppConstants.errorColor,
                  size: 32,
                ),
                const SizedBox(width: AppConstants.paddingM),
                Expanded(
                  child: Text(
                    widget.message,
                    style: AppConstants.bodyMedium.copyWith(
                      color: AppConstants.errorColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                if (widget.onDismiss != null)
                  IconButton(
                    icon: const Icon(
                      Icons.close,
                      color: AppConstants.errorColor,
                      size: 20,
                    ),
                    onPressed: widget.onDismiss,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
              ],
            ),
            if (widget.onRetry != null) ...[
              const SizedBox(height: AppConstants.paddingS),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: widget.onRetry,
                  icon: const Icon(
                    Icons.refresh,
                    size: 16,
                    color: AppConstants.errorColor,
                  ),
                  label: const Text(
                    'Retry',
                    style: TextStyle(color: AppConstants.errorColor),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Warning feedback widget
class WarningFeedbackWidget extends StatefulWidget {
  final String message;
  final IconData icon;
  final VoidCallback? onDismiss;
  final VoidCallback? onAction;
  final String? actionLabel;
  final Duration duration;

  const WarningFeedbackWidget({
    super.key,
    required this.message,
    this.icon = Icons.warning,
    this.onDismiss,
    this.onAction,
    this.actionLabel,
    this.duration = const Duration(seconds: 4),
  });

  @override
  State<WarningFeedbackWidget> createState() => _WarningFeedbackWidgetState();
}

class _WarningFeedbackWidgetState extends State<WarningFeedbackWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _controller.forward();

    // Auto dismiss after duration
    Future.delayed(widget.duration, () {
      if (mounted) {
        widget.onDismiss?.call();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimationUtils.fadeSlideIn(
      controller: _controller,
      child: Container(
        margin: const EdgeInsets.all(AppConstants.paddingM),
        padding: const EdgeInsets.all(AppConstants.paddingM),
        decoration: BoxDecoration(
          color: AppConstants.warningColor.withOpacity(0.1),
          border: Border.all(color: AppConstants.warningColor),
          borderRadius: BorderRadius.circular(AppConstants.radiusM),
          boxShadow: [
            BoxShadow(
              color: AppConstants.warningColor.withOpacity(0.2),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  widget.icon,
                  color: AppConstants.warningColor,
                  size: 24,
                ),
                const SizedBox(width: AppConstants.paddingM),
                Expanded(
                  child: Text(
                    widget.message,
                    style: AppConstants.bodyMedium.copyWith(
                      color: AppConstants.warningColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                if (widget.onDismiss != null)
                  IconButton(
                    icon: const Icon(
                      Icons.close,
                      color: AppConstants.warningColor,
                      size: 20,
                    ),
                    onPressed: widget.onDismiss,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
              ],
            ),
            if (widget.onAction != null && widget.actionLabel != null) ...[
              const SizedBox(height: AppConstants.paddingS),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: widget.onAction,
                  child: Text(
                    widget.actionLabel!,
                    style: const TextStyle(color: AppConstants.warningColor),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Info feedback widget
class InfoFeedbackWidget extends StatefulWidget {
  final String message;
  final IconData icon;
  final VoidCallback? onDismiss;
  final Duration duration;

  const InfoFeedbackWidget({
    super.key,
    required this.message,
    this.icon = Icons.info,
    this.onDismiss,
    this.duration = const Duration(seconds: 3),
  });

  @override
  State<InfoFeedbackWidget> createState() => _InfoFeedbackWidgetState();
}

class _InfoFeedbackWidgetState extends State<InfoFeedbackWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _controller.forward();

    // Auto dismiss after duration
    Future.delayed(widget.duration, () {
      if (mounted) {
        widget.onDismiss?.call();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimationUtils.fadeSlideIn(
      controller: _controller,
      child: Container(
        margin: const EdgeInsets.all(AppConstants.paddingM),
        padding: const EdgeInsets.all(AppConstants.paddingM),
        decoration: BoxDecoration(
          color: AppConstants.primaryPurple.withOpacity(0.1),
          border: Border.all(color: AppConstants.primaryPurple),
          borderRadius: BorderRadius.circular(AppConstants.radiusM),
          boxShadow: [
            BoxShadow(
              color: AppConstants.primaryPurple.withOpacity(0.2),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Icon(
              widget.icon,
              color: AppConstants.primaryPurple,
              size: 24,
            ),
            const SizedBox(width: AppConstants.paddingM),
            Expanded(
              child: Text(
                widget.message,
                style: AppConstants.bodyMedium.copyWith(
                  color: AppConstants.primaryPurple,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (widget.onDismiss != null)
              IconButton(
                icon: const Icon(
                  Icons.close,
                  color: AppConstants.primaryPurple,
                  size: 20,
                ),
                onPressed: widget.onDismiss,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
          ],
        ),
      ),
    );
  }
}

/// Floating action feedback (like a toast but more prominent)
class FloatingActionFeedback extends StatefulWidget {
  final String message;
  final FeedbackType type;
  final VoidCallback? onDismiss;
  final VoidCallback? onAction;
  final String? actionLabel;
  final Duration duration;

  const FloatingActionFeedback({
    super.key,
    required this.message,
    required this.type,
    this.onDismiss,
    this.onAction,
    this.actionLabel,
    this.duration = const Duration(seconds: 4),
  });

  @override
  State<FloatingActionFeedback> createState() => _FloatingActionFeedbackState();
}

class _FloatingActionFeedbackState extends State<FloatingActionFeedback>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _controller.forward();

    // Auto dismiss after duration
    Future.delayed(widget.duration, () {
      if (mounted) {
        _controller.reverse().then((_) {
          widget.onDismiss?.call();
        });
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final config = _getFeedbackConfig(widget.type);
    
    return Positioned(
      top: MediaQuery.of(context).padding.top + AppConstants.paddingL,
      left: AppConstants.paddingM,
      right: AppConstants.paddingM,
      child: AnimationUtils.slideFromBottom(
        controller: _controller,
        child: Material(
          elevation: 8,
          borderRadius: BorderRadius.circular(AppConstants.radiusM),
          child: Container(
            padding: const EdgeInsets.all(AppConstants.paddingM),
            decoration: BoxDecoration(
              color: config.backgroundColor,
              borderRadius: BorderRadius.circular(AppConstants.radiusM),
              border: Border.all(color: config.borderColor),
            ),
            child: Row(
              children: [
                Icon(
                  config.icon,
                  color: config.iconColor,
                  size: 24,
                ),
                const SizedBox(width: AppConstants.paddingM),
                Expanded(
                  child: Text(
                    widget.message,
                    style: AppConstants.bodyMedium.copyWith(
                      color: config.textColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                if (widget.onAction != null && widget.actionLabel != null) ...[
                  const SizedBox(width: AppConstants.paddingS),
                  TextButton(
                    onPressed: widget.onAction,
                    child: Text(
                      widget.actionLabel!,
                      style: TextStyle(color: config.actionColor),
                    ),
                  ),
                ],
                IconButton(
                  icon: Icon(
                    Icons.close,
                    color: config.iconColor,
                    size: 20,
                  ),
                  onPressed: () {
                    _controller.reverse().then((_) {
                      widget.onDismiss?.call();
                    });
                  },
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  _FeedbackConfig _getFeedbackConfig(FeedbackType type) {
    switch (type) {
      case FeedbackType.success:
        return _FeedbackConfig(
          icon: Icons.check_circle,
          backgroundColor: AppConstants.successColor.withOpacity(0.1),
          borderColor: AppConstants.successColor,
          iconColor: AppConstants.successColor,
          textColor: AppConstants.successColor,
          actionColor: AppConstants.successColor,
        );
      case FeedbackType.error:
        return _FeedbackConfig(
          icon: Icons.error,
          backgroundColor: AppConstants.errorColor.withOpacity(0.1),
          borderColor: AppConstants.errorColor,
          iconColor: AppConstants.errorColor,
          textColor: AppConstants.errorColor,
          actionColor: AppConstants.errorColor,
        );
      case FeedbackType.warning:
        return _FeedbackConfig(
          icon: Icons.warning,
          backgroundColor: AppConstants.warningColor.withOpacity(0.1),
          borderColor: AppConstants.warningColor,
          iconColor: AppConstants.warningColor,
          textColor: AppConstants.warningColor,
          actionColor: AppConstants.warningColor,
        );
      case FeedbackType.info:
        return _FeedbackConfig(
          icon: Icons.info,
          backgroundColor: AppConstants.primaryPurple.withOpacity(0.1),
          borderColor: AppConstants.primaryPurple,
          iconColor: AppConstants.primaryPurple,
          textColor: AppConstants.primaryPurple,
          actionColor: AppConstants.primaryPurple,
        );
    }
  }
}

/// Configuration class for feedback styling
class _FeedbackConfig {
  final IconData icon;
  final Color backgroundColor;
  final Color borderColor;
  final Color iconColor;
  final Color textColor;
  final Color actionColor;

  const _FeedbackConfig({
    required this.icon,
    required this.backgroundColor,
    required this.borderColor,
    required this.iconColor,
    required this.textColor,
    required this.actionColor,
  });
}

/// Enum for feedback types
enum FeedbackType {
  success,
  error,
  warning,
  info,
}

/// Utility class for showing feedback messages
class FeedbackUtils {
  /// Show success message
  static void showSuccess(
    BuildContext context,
    String message, {
    Duration duration = const Duration(seconds: 3),
  }) {
    final overlay = Overlay.of(context);
    late OverlayEntry overlayEntry;
    
    overlayEntry = OverlayEntry(
      builder: (context) => FloatingActionFeedback(
        message: message,
        type: FeedbackType.success,
        duration: duration,
        onDismiss: () => overlayEntry.remove(),
      ),
    );
    
    overlay.insert(overlayEntry);
  }

  /// Show error message
  static void showError(
    BuildContext context,
    String message, {
    Duration duration = const Duration(seconds: 5),
    VoidCallback? onRetry,
  }) {
    final overlay = Overlay.of(context);
    late OverlayEntry overlayEntry;
    
    overlayEntry = OverlayEntry(
      builder: (context) => FloatingActionFeedback(
        message: message,
        type: FeedbackType.error,
        duration: duration,
        onDismiss: () => overlayEntry.remove(),
        onAction: onRetry,
        actionLabel: onRetry != null ? 'Retry' : null,
      ),
    );
    
    overlay.insert(overlayEntry);
  }

  /// Show warning message
  static void showWarning(
    BuildContext context,
    String message, {
    Duration duration = const Duration(seconds: 4),
    VoidCallback? onAction,
    String? actionLabel,
  }) {
    final overlay = Overlay.of(context);
    late OverlayEntry overlayEntry;
    
    overlayEntry = OverlayEntry(
      builder: (context) => FloatingActionFeedback(
        message: message,
        type: FeedbackType.warning,
        duration: duration,
        onDismiss: () => overlayEntry.remove(),
        onAction: onAction,
        actionLabel: actionLabel,
      ),
    );
    
    overlay.insert(overlayEntry);
  }

  /// Show info message
  static void showInfo(
    BuildContext context,
    String message, {
    Duration duration = const Duration(seconds: 3),
  }) {
    final overlay = Overlay.of(context);
    late OverlayEntry overlayEntry;
    
    overlayEntry = OverlayEntry(
      builder: (context) => FloatingActionFeedback(
        message: message,
        type: FeedbackType.info,
        duration: duration,
        onDismiss: () => overlayEntry.remove(),
      ),
    );
    
    overlay.insert(overlayEntry);
  }
}