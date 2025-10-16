import 'package:flutter/material.dart';
import '../utils/constants.dart';

/// Custom loading indicator with app branding
class AppLoadingIndicator extends StatelessWidget {
  final double? size;
  final Color? color;
  final String? message;

  const AppLoadingIndicator({
    super.key,
    this.size,
    this.color,
    this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(
          width: size ?? AppConstants.iconL,
          height: size ?? AppConstants.iconL,
          child: CircularProgressIndicator(
            color: color ?? AppConstants.primaryPurple,
            strokeWidth: 3,
          ),
        ),
        if (message != null) ...[
          const SizedBox(height: AppConstants.paddingM),
          Text(
            message!,
            style: AppConstants.bodyMedium.copyWith(
              color: AppConstants.secondaryTextColor,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ],
    );
  }
}

/// Full screen loading overlay
class LoadingOverlay extends StatelessWidget {
  final String? message;
  final bool isVisible;

  const LoadingOverlay({
    super.key,
    this.message,
    this.isVisible = true,
  });

  @override
  Widget build(BuildContext context) {
    if (!isVisible) return const SizedBox.shrink();

    return Container(
      color: Colors.black.withOpacity(0.5),
      child: Center(
        child: Container(
          padding: const EdgeInsets.all(AppConstants.paddingL),
          decoration: BoxDecoration(
            color: AppConstants.cardBackground,
            borderRadius: BorderRadius.circular(AppConstants.radiusM),
          ),
          child: AppLoadingIndicator(
            message: message ?? 'Loading...',
          ),
        ),
      ),
    );
  }
}

/// Compact loading indicator for inline use
class CompactLoadingIndicator extends StatelessWidget {
  final String? message;
  final Color? color;

  const CompactLoadingIndicator({
    super.key,
    this.message,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppConstants.paddingM),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: AppConstants.iconM,
            height: AppConstants.iconM,
            child: CircularProgressIndicator(
              color: color ?? AppConstants.primaryPurple,
              strokeWidth: 2,
            ),
          ),
          if (message != null) ...[
            const SizedBox(width: AppConstants.paddingM),
            Text(
              message!,
              style: AppConstants.bodyMedium.copyWith(
                color: AppConstants.secondaryTextColor,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Linear progress indicator with custom styling
class AppProgressBar extends StatelessWidget {
  final double? value;
  final String? label;
  final Color? backgroundColor;
  final Color? valueColor;

  const AppProgressBar({
    super.key,
    this.value,
    this.label,
    this.backgroundColor,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null) ...[
          Text(
            label!,
            style: AppConstants.bodyMedium,
          ),
          const SizedBox(height: AppConstants.paddingS),
        ],
        LinearProgressIndicator(
          value: value,
          backgroundColor: backgroundColor ?? AppConstants.surfaceColor,
          valueColor: AlwaysStoppedAnimation<Color>(
            valueColor ?? AppConstants.primaryPurple,
          ),
          minHeight: 6,
        ),
        if (value != null) ...[
          const SizedBox(height: AppConstants.paddingXS),
          Text(
            '${(value! * 100).toInt()}%',
            style: AppConstants.caption,
          ),
        ],
      ],
    );
  }
}

/// Circular progress indicator with percentage
class CircularProgressWithPercentage extends StatelessWidget {
  final double value;
  final double size;
  final Color? backgroundColor;
  final Color? valueColor;
  final TextStyle? textStyle;

  const CircularProgressWithPercentage({
    super.key,
    required this.value,
    this.size = 60,
    this.backgroundColor,
    this.valueColor,
    this.textStyle,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        children: [
          SizedBox(
            width: size,
            height: size,
            child: CircularProgressIndicator(
              value: value,
              backgroundColor: backgroundColor ?? AppConstants.surfaceColor,
              valueColor: AlwaysStoppedAnimation<Color>(
                valueColor ?? AppConstants.primaryPurple,
              ),
              strokeWidth: 4,
            ),
          ),
          Center(
            child: Text(
              '${(value * 100).toInt()}%',
              style: textStyle ?? AppConstants.bodySmall.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Pulsing loading animation
class PulsingLoadingIndicator extends StatefulWidget {
  final double size;
  final Color color;

  const PulsingLoadingIndicator({
    super.key,
    this.size = 40,
    this.color = AppConstants.primaryPurple,
  });

  @override
  State<PulsingLoadingIndicator> createState() => _PulsingLoadingIndicatorState();
}

class _PulsingLoadingIndicatorState extends State<PulsingLoadingIndicator>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _animation = Tween<double>(
      begin: 0.5,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
    _animationController.repeat(reverse: true);
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Opacity(
          opacity: _animation.value,
          child: Container(
            width: widget.size,
            height: widget.size,
            decoration: BoxDecoration(
              color: widget.color,
              shape: BoxShape.circle,
            ),
          ),
        );
      },
    );
  }
}

/// Dots loading animation
class DotsLoadingIndicator extends StatefulWidget {
  final Color color;
  final double size;

  const DotsLoadingIndicator({
    super.key,
    this.color = AppConstants.primaryPurple,
    this.size = 8,
  });

  @override
  State<DotsLoadingIndicator> createState() => _DotsLoadingIndicatorState();
}

class _DotsLoadingIndicatorState extends State<DotsLoadingIndicator>
    with TickerProviderStateMixin {
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );
    _animationController.repeat();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(3, (index) {
            final delay = index * 0.2;
            final animationValue = (_animationController.value - delay).clamp(0.0, 1.0);
            final scale = (animationValue * 2).clamp(0.5, 1.0);
            
            return Container(
              margin: EdgeInsets.only(
                right: index < 2 ? AppConstants.paddingXS : 0,
              ),
              child: Transform.scale(
                scale: scale,
                child: Container(
                  width: widget.size,
                  height: widget.size,
                  decoration: BoxDecoration(
                    color: widget.color,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            );
          }),
        );
      },
    );
  }
}

/// Loading button with spinner
class LoadingButton extends StatelessWidget {
  final String text;
  final bool isLoading;
  final VoidCallback? onPressed;
  final ButtonStyle? style;

  const LoadingButton({
    super.key,
    required this.text,
    this.isLoading = false,
    this.onPressed,
    this.style,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: isLoading ? null : onPressed,
      style: style,
      child: isLoading
          ? Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(
                  width: AppConstants.iconS,
                  height: AppConstants.iconS,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2,
                  ),
                ),
                const SizedBox(width: AppConstants.paddingS),
                Text(text),
              ],
            )
          : Text(text),
    );
  }
}

/// Refresh indicator with custom styling
class AppRefreshIndicator extends StatelessWidget {
  final Widget child;
  final Future<void> Function() onRefresh;
  final Color? color;

  const AppRefreshIndicator({
    super.key,
    required this.child,
    required this.onRefresh,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      color: color ?? AppConstants.primaryPurple,
      backgroundColor: AppConstants.cardBackground,
      child: child,
    );
  }
}

/// Loading state for lists
class ListLoadingIndicator extends StatelessWidget {
  final String? message;

  const ListLoadingIndicator({
    super.key,
    this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppConstants.paddingL),
      child: Column(
        children: [
          const AppLoadingIndicator(),
          if (message != null) ...[
            const SizedBox(height: AppConstants.paddingM),
            Text(
              message!,
              style: AppConstants.bodyMedium.copyWith(
                color: AppConstants.secondaryTextColor,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }
}
/// Simple loading spinner (alias for AppLoadingIndicator)
class LoadingSpinner extends StatelessWidget {
  final double? size;
  final Color? color;
  final String? message;

  const LoadingSpinner({
    super.key,
    this.size,
    this.color,
    this.message,
  });

  @override
  Widget build(BuildContext context) {
    return AppLoadingIndicator(
      size: size,
      color: color,
      message: message,
    );
  }
}

/// Loading widget (alias for AppLoadingIndicator)
class LoadingWidget extends StatelessWidget {
  final String? message;

  const LoadingWidget({
    super.key,
    this.message,
  });

  @override
  Widget build(BuildContext context) {
    return AppLoadingIndicator(message: message);
  }
}

/// Full screen loading screen
class LoadingScreen extends StatelessWidget {
  final String? message;

  const LoadingScreen({
    super.key,
    this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppConstants.backgroundColor,
      body: Center(
        child: AppLoadingIndicator(
          message: message ?? 'Loading...',
        ),
      ),
    );
  }
}