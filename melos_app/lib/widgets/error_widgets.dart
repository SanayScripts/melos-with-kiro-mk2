import 'package:flutter/material.dart';
import '../utils/constants.dart';

/// Generic error widget with retry functionality
class AppErrorWidget extends StatelessWidget {
  final String title;
  final String message;
  final IconData? icon;
  final String? buttonText;
  final VoidCallback? onRetry;
  final bool showRetryButton;

  const AppErrorWidget({
    super.key,
    required this.title,
    required this.message,
    this.icon,
    this.buttonText,
    this.onRetry,
    this.showRetryButton = true,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.paddingL),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon ?? Icons.error_outline,
              size: AppConstants.iconXL * 2,
              color: AppConstants.errorColor,
            ),
            const SizedBox(height: AppConstants.paddingL),
            Text(
              title,
              style: AppConstants.headingSmall.copyWith(
                color: AppConstants.errorColor,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppConstants.paddingM),
            Text(
              message,
              style: AppConstants.bodyMedium.copyWith(
                color: AppConstants.secondaryTextColor,
              ),
              textAlign: TextAlign.center,
            ),
            if (showRetryButton && onRetry != null) ...[
              const SizedBox(height: AppConstants.paddingL),
              ElevatedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
                label: Text(buttonText ?? 'Try Again'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Network error widget for connection issues
class NetworkErrorWidget extends StatelessWidget {
  final VoidCallback? onRetry;

  const NetworkErrorWidget({
    super.key,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return AppErrorWidget(
      title: 'No Internet Connection',
      message: 'Please check your internet connection and try again.',
      icon: Icons.wifi_off,
      onRetry: onRetry,
    );
  }
}

/// Server error widget for API failures
class ServerErrorWidget extends StatelessWidget {
  final VoidCallback? onRetry;
  final String? customMessage;

  const ServerErrorWidget({
    super.key,
    this.onRetry,
    this.customMessage,
  });

  @override
  Widget build(BuildContext context) {
    return AppErrorWidget(
      title: 'Server Error',
      message: customMessage ?? 'Something went wrong on our end. Please try again later.',
      icon: Icons.cloud_off,
      onRetry: onRetry,
    );
  }
}

/// Permission error widget for denied permissions
class PermissionErrorWidget extends StatelessWidget {
  final String permissionType;
  final VoidCallback? onRetry;

  const PermissionErrorWidget({
    super.key,
    required this.permissionType,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return AppErrorWidget(
      title: '$permissionType Permission Required',
      message: 'This feature requires $permissionType permission to work properly.',
      icon: Icons.security,
      buttonText: 'Grant Permission',
      onRetry: onRetry,
    );
  }
}

/// Authentication error widget
class AuthErrorWidget extends StatelessWidget {
  final VoidCallback? onRetry;

  const AuthErrorWidget({
    super.key,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return AppErrorWidget(
      title: 'Authentication Error',
      message: 'Please sign in again to continue.',
      icon: Icons.lock_outline,
      buttonText: 'Sign In',
      onRetry: onRetry,
    );
  }
}

/// Spotify connection error widget
class SpotifyErrorWidget extends StatelessWidget {
  final VoidCallback? onRetry;

  const SpotifyErrorWidget({
    super.key,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return AppErrorWidget(
      title: 'Spotify Connection Error',
      message: 'Unable to connect to Spotify. Please reconnect your account.',
      icon: Icons.music_off,
      buttonText: 'Reconnect Spotify',
      onRetry: onRetry,
    );
  }
}

/// Compact error widget for inline use
class CompactErrorWidget extends StatelessWidget {
  final String message;
  final VoidCallback? onRetry;

  const CompactErrorWidget({
    super.key,
    required this.message,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppConstants.paddingM),
      margin: const EdgeInsets.symmetric(
        horizontal: AppConstants.paddingM,
        vertical: AppConstants.paddingS,
      ),
      decoration: BoxDecoration(
        color: AppConstants.errorColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppConstants.radiusM),
        border: Border.all(
          color: AppConstants.errorColor.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.error_outline,
            color: AppConstants.errorColor,
            size: AppConstants.iconM,
          ),
          const SizedBox(width: AppConstants.paddingM),
          Expanded(
            child: Text(
              message,
              style: AppConstants.bodyMedium.copyWith(
                color: AppConstants.errorColor,
              ),
            ),
          ),
          if (onRetry != null) ...[
            const SizedBox(width: AppConstants.paddingM),
            TextButton(
              onPressed: onRetry,
              child: const Text('Retry'),
            ),
          ],
        ],
      ),
    );
  }
}

/// Error banner widget for top-level errors
class ErrorBanner extends StatelessWidget {
  final String message;
  final VoidCallback? onDismiss;
  final VoidCallback? onRetry;

  const ErrorBanner({
    super.key,
    required this.message,
    this.onDismiss,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppConstants.paddingM),
      decoration: const BoxDecoration(
        color: AppConstants.errorColor,
      ),
      child: SafeArea(
        bottom: false,
        child: Row(
          children: [
            const Icon(
              Icons.error_outline,
              color: Colors.white,
              size: AppConstants.iconM,
            ),
            const SizedBox(width: AppConstants.paddingM),
            Expanded(
              child: Text(
                message,
                style: AppConstants.bodyMedium.copyWith(
                  color: Colors.white,
                ),
              ),
            ),
            if (onRetry != null) ...[
              TextButton(
                onPressed: onRetry,
                child: Text(
                  'Retry',
                  style: AppConstants.bodyMedium.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
            if (onDismiss != null) ...[
              IconButton(
                onPressed: onDismiss,
                icon: const Icon(
                  Icons.close,
                  color: Colors.white,
                  size: AppConstants.iconM,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Form field error widget
class FormFieldError extends StatelessWidget {
  final String message;

  const FormFieldError({
    super.key,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(
        top: AppConstants.paddingXS,
        left: AppConstants.paddingM,
      ),
      child: Row(
        children: [
          Icon(
            Icons.error_outline,
            size: AppConstants.iconS,
            color: AppConstants.errorColor,
          ),
          const SizedBox(width: AppConstants.paddingXS),
          Expanded(
            child: Text(
              message,
              style: AppConstants.bodySmall.copyWith(
                color: AppConstants.errorColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}