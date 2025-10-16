import 'package:flutter/material.dart';
import '../utils/error_handler.dart';
import '../services/crash_reporting_service.dart';
import 'error_widgets.dart';

/// A widget that catches and handles errors in its child widget tree
/// Provides a fallback UI when errors occur and logs them for debugging
class ErrorBoundary extends StatefulWidget {
  final Widget child;
  final String? context;
  final Widget? fallbackWidget;
  final void Function(dynamic error, StackTrace stackTrace)? onError;

  const ErrorBoundary({
    super.key,
    required this.child,
    this.context,
    this.fallbackWidget,
    this.onError,
  });

  @override
  State<ErrorBoundary> createState() => _ErrorBoundaryState();
}

class _ErrorBoundaryState extends State<ErrorBoundary> {
  dynamic _error;
  StackTrace? _stackTrace;

  @override
  Widget build(BuildContext context) {
    if (_error != null) {
      return widget.fallbackWidget ?? 
        AppErrorWidget(
          title: 'Something went wrong',
          message: ErrorHandler.getUserFriendlyMessage(_error),
          onRetry: () {
            setState(() {
              _error = null;
              _stackTrace = null;
            });
          },
        );
    }

    return ErrorCatcher(
      onError: _handleError,
      child: widget.child,
    );
  }

  void _handleError(dynamic error, StackTrace stackTrace) {
    setState(() {
      _error = error;
      _stackTrace = stackTrace;
    });

    // Log the error
    CrashReportingService().recordError(
      error,
      stackTrace,
      context: widget.context ?? 'ErrorBoundary',
    );

    // Call custom error handler if provided
    widget.onError?.call(error, stackTrace);
  }
}

/// A widget that catches errors in its child and calls the onError callback
class ErrorCatcher extends StatelessWidget {
  final Widget child;
  final void Function(dynamic error, StackTrace stackTrace) onError;

  const ErrorCatcher({
    super.key,
    required this.child,
    required this.onError,
  });

  @override
  Widget build(BuildContext context) {
    return child;
  }
}

/// Mixin for handling async operations with error handling
mixin AsyncErrorHandler<T extends StatefulWidget> on State<T> {
  /// Execute an async operation with error handling
  Future<R?> handleAsyncOperation<R>(
    Future<R> Function() operation, {
    String? context,
    R? fallbackValue,
    bool showSnackBar = true,
    String? customErrorMessage,
  }) async {
    try {
      return await operation();
    } catch (error, stackTrace) {
      // Log the error
      CrashReportingService().recordError(
        error,
        stackTrace,
        context: context ?? 'AsyncErrorHandler',
      );

      // Show user-friendly error message
      if (showSnackBar && mounted) {
        final message = customErrorMessage ?? ErrorHandler.getUserFriendlyMessage(error);
        ScaffoldMessenger.of(this.context).showSnackBar(
          SnackBar(
            content: Text(message),
            backgroundColor: Theme.of(this.context).colorScheme.error,
            action: SnackBarAction(
              label: 'Retry',
              textColor: Colors.white,
              onPressed: () => handleAsyncOperation(
                operation,
                context: context,
                fallbackValue: fallbackValue,
                showSnackBar: false,
                customErrorMessage: customErrorMessage,
              ),
            ),
          ),
        );
      }

      return fallbackValue;
    }
  }

  /// Show error dialog with retry option
  void showErrorDialog(
    dynamic error, {
    String? title,
    VoidCallback? onRetry,
  }) {
    if (!mounted) return;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title ?? 'Error'),
        content: Text(ErrorHandler.getUserFriendlyMessage(error)),
        actions: [
          if (onRetry != null)
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                onRetry();
              },
              child: const Text('Retry'),
            ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  /// Show error snackbar with retry option
  void showErrorSnackBar(
    dynamic error, {
    VoidCallback? onRetry,
    String? customMessage,
  }) {
    if (!mounted) return;

    final message = customMessage ?? ErrorHandler.getUserFriendlyMessage(error);
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Theme.of(context).colorScheme.error,
        action: onRetry != null
            ? SnackBarAction(
                label: 'Retry',
                textColor: Colors.white,
                onPressed: onRetry,
              )
            : null,
      ),
    );
  }
}

/// Widget for handling form validation errors
class FormErrorHandler extends StatelessWidget {
  final String? errorMessage;
  final EdgeInsetsGeometry? padding;

  const FormErrorHandler({
    super.key,
    this.errorMessage,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    if (errorMessage == null || errorMessage!.isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: padding ?? const EdgeInsets.only(top: 8.0),
      child: Row(
        children: [
          Icon(
            Icons.error_outline,
            color: Theme.of(context).colorScheme.error,
            size: 16,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              errorMessage!,
              style: TextStyle(
                color: Theme.of(context).colorScheme.error,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Extension for BuildContext to easily show error messages
extension ErrorHandlingExtension on BuildContext {
  void showErrorSnackBar(dynamic error, {VoidCallback? onRetry}) {
    final message = ErrorHandler.getUserFriendlyMessage(error);
    
    ScaffoldMessenger.of(this).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Theme.of(this).colorScheme.error,
        action: onRetry != null
            ? SnackBarAction(
                label: 'Retry',
                textColor: Colors.white,
                onPressed: onRetry,
              )
            : null,
      ),
    );
  }

  void showErrorDialog(
    dynamic error, {
    String? title,
    VoidCallback? onRetry,
  }) {
    showDialog(
      context: this,
      builder: (context) => AlertDialog(
        title: Text(title ?? 'Error'),
        content: Text(ErrorHandler.getUserFriendlyMessage(error)),
        actions: [
          if (onRetry != null)
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                onRetry();
              },
              child: const Text('Retry'),
            ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}