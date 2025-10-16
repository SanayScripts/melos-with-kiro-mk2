import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:http/http.dart' as http;

/// Comprehensive error handling utility for the MELOS app
/// Provides centralized error handling, user-friendly messages, and retry mechanisms
class ErrorHandler {
  static const int _maxRetries = 3;
  static const Duration _baseDelay = Duration(seconds: 1);

  /// Execute an operation with automatic retry logic and error handling
  static Future<T> withRetry<T>(
    Future<T> Function() operation, {
    int maxRetries = _maxRetries,
    Duration baseDelay = _baseDelay,
    String? context,
    bool Function(dynamic error)? shouldRetry,
  }) async {
    int attempt = 0;
    dynamic lastError;

    while (attempt < maxRetries) {
      try {
        return await operation();
      } catch (error) {
        lastError = error;
        attempt++;

        // Log the error with context
        logError(error, context: context, attempt: attempt);

        // Check if we should retry this error
        if (attempt >= maxRetries || (shouldRetry != null && !shouldRetry(error))) {
          break;
        }

        // Don't retry certain types of errors
        if (!_shouldRetryError(error)) {
          break;
        }

        // Exponential backoff with jitter
        final delay = Duration(
          milliseconds: (baseDelay.inMilliseconds * (1 << (attempt - 1))) + 
                       (DateTime.now().millisecondsSinceEpoch % 1000),
        );
        
        await Future.delayed(delay);
      }
    }

    // If we get here, all retries failed
    throw AppException.fromError(lastError, context: context);
  }

  /// Execute an operation with timeout and error handling
  static Future<T> withTimeout<T>(
    Future<T> Function() operation, {
    Duration timeout = const Duration(seconds: 30),
    String? context,
  }) async {
    try {
      return await operation().timeout(timeout);
    } on TimeoutException {
      throw AppException(
        type: AppExceptionType.timeout,
        message: 'Operation timed out. Please check your connection and try again.',
        context: context,
      );
    } catch (error) {
      throw AppException.fromError(error, context: context);
    }
  }

  /// Execute an operation with both retry and timeout
  static Future<T> withRetryAndTimeout<T>(
    Future<T> Function() operation, {
    int maxRetries = _maxRetries,
    Duration timeout = const Duration(seconds: 30),
    Duration baseDelay = _baseDelay,
    String? context,
  }) async {
    return withRetry(
      () => withTimeout(operation, timeout: timeout, context: context),
      maxRetries: maxRetries,
      baseDelay: baseDelay,
      context: context,
    );
  }

  /// Log error with context and metadata
  static void logError(
    dynamic error, {
    String? context,
    int? attempt,
    Map<String, dynamic>? metadata,
  }) {
    final errorInfo = {
      'error': error.toString(),
      'type': error.runtimeType.toString(),
      'context': context,
      'attempt': attempt,
      'timestamp': DateTime.now().toIso8601String(),
      ...?metadata,
    };

    if (kDebugMode) {
      debugPrint('ERROR: ${errorInfo.toString()}');
    }

    // In production, you would send this to a crash reporting service
    // like Firebase Crashlytics, Sentry, etc.
    // FirebaseCrashlytics.instance.recordError(error, stackTrace, context: context);
  }

  /// Get user-friendly error message from any error
  static String getUserFriendlyMessage(dynamic error) {
    if (error is AppException) {
      return error.message;
    }

    if (error is FirebaseAuthException) {
      return _getAuthErrorMessage(error);
    }

    if (error is FirebaseException) {
      return _getFirestoreErrorMessage(error);
    }

    if (error is SocketException) {
      return 'No internet connection. Please check your network and try again.';
    }

    if (error is TimeoutException) {
      return 'Request timed out. Please try again.';
    }

    if (error is http.ClientException) {
      return 'Network error occurred. Please check your connection.';
    }

    if (error is FormatException) {
      return 'Invalid data format received. Please try again.';
    }

    // Generic fallback
    return 'Something went wrong. Please try again.';
  }

  /// Determine if an error should be retried
  static bool _shouldRetryError(dynamic error) {
    // Don't retry authentication errors
    if (error is FirebaseAuthException) {
      return false;
    }

    // Don't retry validation errors
    if (error is AppException && error.type == AppExceptionType.validation) {
      return false;
    }

    // Don't retry permission errors
    if (error is FirebaseException && error.code == 'permission-denied') {
      return false;
    }

    // Retry network and timeout errors
    if (error is SocketException || 
        error is TimeoutException || 
        error is http.ClientException) {
      return true;
    }

    // Retry Firestore unavailable errors
    if (error is FirebaseException && 
        (error.code == 'unavailable' || error.code == 'deadline-exceeded')) {
      return true;
    }

    // Default to not retrying
    return false;
  }

  /// Get user-friendly message for Firebase Auth errors
  static String _getAuthErrorMessage(FirebaseAuthException error) {
    switch (error.code) {
      case 'user-not-found':
        return 'No account found with this email address.';
      case 'wrong-password':
        return 'Incorrect password. Please try again.';
      case 'email-already-in-use':
        return 'An account already exists with this email address.';
      case 'weak-password':
        return 'Password is too weak. Please choose a stronger password.';
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'user-disabled':
        return 'This account has been disabled. Please contact support.';
      case 'too-many-requests':
        return 'Too many failed attempts. Please try again later.';
      case 'operation-not-allowed':
        return 'This sign-in method is not enabled. Please contact support.';
      case 'requires-recent-login':
        return 'Please sign in again to complete this action.';
      case 'credential-already-in-use':
        return 'This account is already linked to another user.';
      case 'invalid-credential':
        return 'The provided credentials are invalid.';
      case 'account-exists-with-different-credential':
        return 'An account already exists with the same email but different sign-in method.';
      default:
        return 'Authentication failed. Please try again.';
    }
  }

  /// Get user-friendly message for Firestore errors
  static String _getFirestoreErrorMessage(FirebaseException error) {
    switch (error.code) {
      case 'permission-denied':
        return 'You don\'t have permission to perform this action.';
      case 'not-found':
        return 'The requested data was not found.';
      case 'already-exists':
        return 'This data already exists.';
      case 'resource-exhausted':
        return 'Service is temporarily overloaded. Please try again later.';
      case 'failed-precondition':
        return 'Operation failed due to invalid conditions.';
      case 'aborted':
        return 'Operation was aborted due to a conflict. Please try again.';
      case 'out-of-range':
        return 'Invalid data range provided.';
      case 'unimplemented':
        return 'This feature is not yet available.';
      case 'internal':
        return 'Internal server error. Please try again later.';
      case 'unavailable':
        return 'Service is temporarily unavailable. Please try again.';
      case 'data-loss':
        return 'Data corruption detected. Please contact support.';
      case 'unauthenticated':
        return 'Please sign in to continue.';
      case 'deadline-exceeded':
        return 'Request timed out. Please try again.';
      case 'cancelled':
        return 'Operation was cancelled.';
      default:
        return 'Database error occurred. Please try again.';
    }
  }
}

/// Custom exception class for application-specific errors
class AppException implements Exception {
  final AppExceptionType type;
  final String message;
  final String? context;
  final dynamic originalError;

  const AppException({
    required this.type,
    required this.message,
    this.context,
    this.originalError,
  });

  /// Create AppException from any error
  factory AppException.fromError(dynamic error, {String? context}) {
    if (error is AppException) {
      return error;
    }

    AppExceptionType type;
    String message;

    if (error is FirebaseAuthException) {
      type = AppExceptionType.authentication;
      message = ErrorHandler._getAuthErrorMessage(error);
    } else if (error is FirebaseException) {
      type = AppExceptionType.database;
      message = ErrorHandler._getFirestoreErrorMessage(error);
    } else if (error is SocketException) {
      type = AppExceptionType.network;
      message = 'No internet connection. Please check your network and try again.';
    } else if (error is TimeoutException) {
      type = AppExceptionType.timeout;
      message = 'Request timed out. Please try again.';
    } else if (error is http.ClientException) {
      type = AppExceptionType.network;
      message = 'Network error occurred. Please check your connection.';
    } else if (error is FormatException) {
      type = AppExceptionType.validation;
      message = 'Invalid data format received. Please try again.';
    } else {
      type = AppExceptionType.unknown;
      message = 'Something went wrong. Please try again.';
    }

    return AppException(
      type: type,
      message: message,
      context: context,
      originalError: error,
    );
  }

  @override
  String toString() {
    return 'AppException: $message${context != null ? ' (Context: $context)' : ''}';
  }
}

/// Types of application exceptions
enum AppExceptionType {
  authentication,
  database,
  network,
  timeout,
  validation,
  permission,
  notFound,
  unknown,
}