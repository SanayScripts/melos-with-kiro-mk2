import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

/// Service for logging and reporting crashes and errors
/// In production, this would integrate with services like Firebase Crashlytics
class CrashReportingService {
  static final CrashReportingService _instance = CrashReportingService._internal();
  factory CrashReportingService() => _instance;
  CrashReportingService._internal();

  static const String _errorLogKey = 'error_logs';
  static const int _maxStoredErrors = 100;

  /// Initialize crash reporting service
  Future<void> initialize() async {
    // Set up global error handlers
    FlutterError.onError = (FlutterErrorDetails details) {
      recordFlutterError(details);
    };

    // Handle errors outside of Flutter
    PlatformDispatcher.instance.onError = (error, stack) {
      recordError(error, stack, context: 'Platform Error');
      return true;
    };

    // Clean up old error logs
    await _cleanupOldLogs();
  }

  /// Record a Flutter framework error
  void recordFlutterError(FlutterErrorDetails details) {
    final errorData = {
      'type': 'flutter_error',
      'error': details.exception.toString(),
      'stack': details.stack.toString(),
      'library': details.library,
      'context': details.context?.toString(),
      'timestamp': DateTime.now().toIso8601String(),
      'fatal': true, // FlutterErrorDetails are generally considered fatal
    };

    _logError(errorData);

    // Also print to console in debug mode
    if (kDebugMode) {
      FlutterError.presentError(details);
    }
  }

  /// Record a general error with stack trace
  void recordError(
    dynamic error,
    StackTrace? stackTrace, {
    String? context,
    Map<String, dynamic>? metadata,
    bool fatal = false,
  }) {
    final errorData = {
      'type': 'general_error',
      'error': error.toString(),
      'error_type': error.runtimeType.toString(),
      'stack': stackTrace?.toString(),
      'context': context,
      'metadata': metadata,
      'timestamp': DateTime.now().toIso8601String(),
      'fatal': fatal,
    };

    _logError(errorData);

    if (kDebugMode) {
      debugPrint('ERROR RECORDED: ${errorData.toString()}');
    }
  }

  /// Record a custom message or event
  void recordMessage(
    String message, {
    String level = 'info',
    Map<String, dynamic>? metadata,
  }) {
    final messageData = {
      'type': 'message',
      'message': message,
      'level': level,
      'metadata': metadata,
      'timestamp': DateTime.now().toIso8601String(),
    };

    _logError(messageData);

    if (kDebugMode) {
      debugPrint('MESSAGE RECORDED: $message');
    }
  }

  /// Set user identifier for crash reports
  void setUserId(String userId) {
    _setUserAttribute('user_id', userId);
  }

  /// Set user email for crash reports
  void setUserEmail(String email) {
    _setUserAttribute('user_email', email);
  }

  /// Set custom user attribute
  void setUserAttribute(String key, String value) {
    _setUserAttribute(key, value);
  }

  /// Get stored error logs (for debugging or manual reporting)
  Future<List<Map<String, dynamic>>> getStoredErrors() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final errorLogsJson = prefs.getStringList(_errorLogKey) ?? [];
      
      return errorLogsJson
          .map((json) => jsonDecode(json) as Map<String, dynamic>)
          .toList();
    } catch (e) {
      debugPrint('Failed to get stored errors: $e');
      return [];
    }
  }

  /// Clear all stored error logs
  Future<void> clearStoredErrors() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_errorLogKey);
    } catch (e) {
      debugPrint('Failed to clear stored errors: $e');
    }
  }

  /// Get error statistics
  Future<Map<String, int>> getErrorStatistics() async {
    try {
      final errors = await getStoredErrors();
      final stats = <String, int>{};

      for (final error in errors) {
        final type = error['error_type'] as String? ?? 'unknown';
        stats[type] = (stats[type] ?? 0) + 1;
      }

      return stats;
    } catch (e) {
      debugPrint('Failed to get error statistics: $e');
      return {};
    }
  }

  /// Export error logs as JSON string (for manual reporting)
  Future<String> exportErrorLogs() async {
    try {
      final errors = await getStoredErrors();
      return jsonEncode({
        'export_timestamp': DateTime.now().toIso8601String(),
        'error_count': errors.length,
        'errors': errors,
      });
    } catch (e) {
      debugPrint('Failed to export error logs: $e');
      return '{"error": "Failed to export logs"}';
    }
  }

  // Private methods

  /// Store error data locally
  void _logError(Map<String, dynamic> errorData) {
    // Store locally for debugging and potential manual reporting
    _storeErrorLocally(errorData);

    // In production, you would send to crash reporting service here
    // Examples:
    // - Firebase Crashlytics: FirebaseCrashlytics.instance.recordError(...)
    // - Sentry: Sentry.captureException(...)
    // - Bugsnag: Bugsnag.notify(...)
  }

  /// Store error in local storage
  Future<void> _storeErrorLocally(Map<String, dynamic> errorData) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final errorLogsJson = prefs.getStringList(_errorLogKey) ?? [];
      
      // Add new error
      errorLogsJson.add(jsonEncode(errorData));
      
      // Keep only the most recent errors
      if (errorLogsJson.length > _maxStoredErrors) {
        errorLogsJson.removeRange(0, errorLogsJson.length - _maxStoredErrors);
      }
      
      await prefs.setStringList(_errorLogKey, errorLogsJson);
    } catch (e) {
      debugPrint('Failed to store error locally: $e');
    }
  }

  /// Set user attribute in local storage
  Future<void> _setUserAttribute(String key, String value) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_$key', value);
    } catch (e) {
      debugPrint('Failed to set user attribute: $e');
    }
  }

  /// Clean up old error logs
  Future<void> _cleanupOldLogs() async {
    try {
      final errors = await getStoredErrors();
      final cutoffDate = DateTime.now().subtract(const Duration(days: 30));
      
      final recentErrors = errors.where((error) {
        final timestamp = DateTime.tryParse(error['timestamp'] as String? ?? '');
        return timestamp != null && timestamp.isAfter(cutoffDate);
      }).toList();

      if (recentErrors.length != errors.length) {
        final prefs = await SharedPreferences.getInstance();
        final recentErrorsJson = recentErrors
            .map((error) => jsonEncode(error))
            .toList();
        
        await prefs.setStringList(_errorLogKey, recentErrorsJson);
      }
    } catch (e) {
      debugPrint('Failed to cleanup old logs: $e');
    }
  }
}