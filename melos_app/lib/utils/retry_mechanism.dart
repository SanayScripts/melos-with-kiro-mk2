import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'error_handler.dart';
import '../services/crash_reporting_service.dart';

/// Comprehensive retry mechanism for various types of operations
class RetryMechanism {
  /// Execute operation with exponential backoff retry
  static Future<T> withExponentialBackoff<T>(
    Future<T> Function() operation, {
    int maxRetries = 3,
    Duration initialDelay = const Duration(seconds: 1),
    double backoffMultiplier = 2.0,
    Duration maxDelay = const Duration(seconds: 30),
    bool Function(dynamic error)? shouldRetry,
    String? context,
  }) async {
    int attempt = 0;
    Duration currentDelay = initialDelay;
    dynamic lastError;

    while (attempt < maxRetries) {
      try {
        return await operation();
      } catch (error) {
        lastError = error;
        attempt++;

        // Log the retry attempt
        CrashReportingService().recordMessage(
          'Retry attempt $attempt/$maxRetries failed',
          level: 'warning',
          metadata: {
            'context': context,
            'error': error.toString(),
            'attempt': attempt,
          },
        );

        // Check if we should retry this error
        if (attempt >= maxRetries || (shouldRetry != null && !shouldRetry(error))) {
          break;
        }

        // Don't retry certain types of errors
        if (!_shouldRetryError(error)) {
          break;
        }

        // Wait before retrying with exponential backoff
        await Future.delayed(currentDelay);
        
        // Calculate next delay with jitter to avoid thundering herd
        final jitter = Random().nextDouble() * 0.1; // 10% jitter
        currentDelay = Duration(
          milliseconds: min(
            (currentDelay.inMilliseconds * backoffMultiplier * (1 + jitter)).round(),
            maxDelay.inMilliseconds,
          ),
        );
      }
    }

    // All retries failed
    throw AppException.fromError(lastError, context: context);
  }

  /// Execute operation with linear backoff retry
  static Future<T> withLinearBackoff<T>(
    Future<T> Function() operation, {
    int maxRetries = 3,
    Duration delay = const Duration(seconds: 2),
    bool Function(dynamic error)? shouldRetry,
    String? context,
  }) async {
    int attempt = 0;
    dynamic lastError;

    while (attempt < maxRetries) {
      try {
        return await operation();
      } catch (error) {
        lastError = error;
        attempt++;

        // Log the retry attempt
        CrashReportingService().recordMessage(
          'Linear retry attempt $attempt/$maxRetries failed',
          level: 'warning',
          metadata: {
            'context': context,
            'error': error.toString(),
            'attempt': attempt,
          },
        );

        // Check if we should retry this error
        if (attempt >= maxRetries || (shouldRetry != null && !shouldRetry(error))) {
          break;
        }

        // Don't retry certain types of errors
        if (!_shouldRetryError(error)) {
          break;
        }

        // Wait before retrying
        await Future.delayed(delay);
      }
    }

    // All retries failed
    throw AppException.fromError(lastError, context: context);
  }

  /// Execute operation with immediate retry (no delay)
  static Future<T> withImmediateRetry<T>(
    Future<T> Function() operation, {
    int maxRetries = 2,
    bool Function(dynamic error)? shouldRetry,
    String? context,
  }) async {
    int attempt = 0;
    dynamic lastError;

    while (attempt < maxRetries) {
      try {
        return await operation();
      } catch (error) {
        lastError = error;
        attempt++;

        // Log the retry attempt
        CrashReportingService().recordMessage(
          'Immediate retry attempt $attempt/$maxRetries failed',
          level: 'warning',
          metadata: {
            'context': context,
            'error': error.toString(),
            'attempt': attempt,
          },
        );

        // Check if we should retry this error
        if (attempt >= maxRetries || (shouldRetry != null && !shouldRetry(error))) {
          break;
        }

        // Don't retry certain types of errors
        if (!_shouldRetryError(error)) {
          break;
        }
      }
    }

    // All retries failed
    throw AppException.fromError(lastError, context: context);
  }

  /// Execute operation with custom retry strategy
  static Future<T> withCustomStrategy<T>(
    Future<T> Function() operation, {
    required List<Duration> retryDelays,
    bool Function(dynamic error)? shouldRetry,
    String? context,
  }) async {
    int attempt = 0;
    dynamic lastError;

    while (attempt <= retryDelays.length) {
      try {
        return await operation();
      } catch (error) {
        lastError = error;

        // Log the retry attempt
        CrashReportingService().recordMessage(
          'Custom retry attempt ${attempt + 1}/${retryDelays.length + 1} failed',
          level: 'warning',
          metadata: {
            'context': context,
            'error': error.toString(),
            'attempt': attempt + 1,
          },
        );

        // Check if we have more retries left
        if (attempt >= retryDelays.length) {
          break;
        }

        // Check if we should retry this error
        if (shouldRetry != null && !shouldRetry(error)) {
          break;
        }

        // Don't retry certain types of errors
        if (!_shouldRetryError(error)) {
          break;
        }

        // Wait before retrying
        await Future.delayed(retryDelays[attempt]);
        attempt++;
      }
    }

    // All retries failed
    throw AppException.fromError(lastError, context: context);
  }

  /// Execute operation with circuit breaker pattern
  static Future<T> withCircuitBreaker<T>(
    Future<T> Function() operation, {
    required String circuitName,
    int failureThreshold = 5,
    Duration timeout = const Duration(seconds: 60),
    String? context,
  }) async {
    final circuitBreaker = _CircuitBreaker.getInstance(circuitName);
    
    if (circuitBreaker.isOpen) {
      if (circuitBreaker.shouldAttemptReset) {
        circuitBreaker.halfOpen();
      } else {
        throw AppException(
          type: AppExceptionType.network,
          message: 'Service is temporarily unavailable. Please try again later.',
          context: context,
        );
      }
    }

    try {
      final result = await operation().timeout(timeout);
      circuitBreaker.recordSuccess();
      return result;
    } catch (error) {
      circuitBreaker.recordFailure();
      
      CrashReportingService().recordError(
        error,
        StackTrace.current,
        context: 'CircuitBreaker.$circuitName',
        metadata: {
          'circuit_state': circuitBreaker.state.toString(),
          'failure_count': circuitBreaker.failureCount,
        },
      );
      
      rethrow;
    }
  }

  /// Determine if an error should be retried
  static bool _shouldRetryError(dynamic error) {
    // Don't retry validation errors
    if (error is AppException && error.type == AppExceptionType.validation) {
      return false;
    }

    // Don't retry authentication errors
    if (error is AppException && error.type == AppExceptionType.authentication) {
      return false;
    }

    // Don't retry permission errors
    if (error is AppException && error.type == AppExceptionType.permission) {
      return false;
    }

    // Retry network and timeout errors
    if (error is AppException && 
        (error.type == AppExceptionType.network || error.type == AppExceptionType.timeout)) {
      return true;
    }

    // Retry database unavailable errors
    if (error is AppException && error.type == AppExceptionType.database) {
      return true;
    }

    // Default to not retrying
    return false;
  }
}

/// Circuit breaker implementation for preventing cascading failures
class _CircuitBreaker {
  static final Map<String, _CircuitBreaker> _instances = {};
  
  final String name;
  final int failureThreshold;
  final Duration timeout;
  
  int _failureCount = 0;
  DateTime? _lastFailureTime;
  _CircuitBreakerState _state = _CircuitBreakerState.closed;

  _CircuitBreaker._(this.name, this.failureThreshold, this.timeout);

  static _CircuitBreaker getInstance(
    String name, {
    int failureThreshold = 5,
    Duration timeout = const Duration(seconds: 60),
  }) {
    return _instances.putIfAbsent(
      name,
      () => _CircuitBreaker._(name, failureThreshold, timeout),
    );
  }

  bool get isOpen => _state == _CircuitBreakerState.open;
  bool get isHalfOpen => _state == _CircuitBreakerState.halfOpen;
  bool get isClosed => _state == _CircuitBreakerState.closed;
  
  int get failureCount => _failureCount;
  _CircuitBreakerState get state => _state;

  bool get shouldAttemptReset {
    if (_lastFailureTime == null) return false;
    return DateTime.now().difference(_lastFailureTime!) > timeout;
  }

  void recordSuccess() {
    _failureCount = 0;
    _state = _CircuitBreakerState.closed;
    _lastFailureTime = null;
  }

  void recordFailure() {
    _failureCount++;
    _lastFailureTime = DateTime.now();
    
    if (_failureCount >= failureThreshold) {
      _state = _CircuitBreakerState.open;
    }
  }

  void halfOpen() {
    _state = _CircuitBreakerState.halfOpen;
  }
}

enum _CircuitBreakerState { closed, open, halfOpen }

/// Retry configuration for different types of operations
class RetryConfig {
  static const network = RetryConfig._(
    maxRetries: 3,
    initialDelay: Duration(seconds: 1),
    backoffMultiplier: 2.0,
    maxDelay: Duration(seconds: 10),
  );

  static const database = RetryConfig._(
    maxRetries: 2,
    initialDelay: Duration(milliseconds: 500),
    backoffMultiplier: 1.5,
    maxDelay: Duration(seconds: 5),
  );

  static const authentication = RetryConfig._(
    maxRetries: 1,
    initialDelay: Duration(seconds: 1),
    backoffMultiplier: 1.0,
    maxDelay: Duration(seconds: 1),
  );

  static const fileUpload = RetryConfig._(
    maxRetries: 3,
    initialDelay: Duration(seconds: 2),
    backoffMultiplier: 2.0,
    maxDelay: Duration(seconds: 30),
  );

  final int maxRetries;
  final Duration initialDelay;
  final double backoffMultiplier;
  final Duration maxDelay;

  const RetryConfig._({
    required this.maxRetries,
    required this.initialDelay,
    required this.backoffMultiplier,
    required this.maxDelay,
  });

  Future<T> execute<T>(
    Future<T> Function() operation, {
    String? context,
    bool Function(dynamic error)? shouldRetry,
  }) {
    return RetryMechanism.withExponentialBackoff(
      operation,
      maxRetries: maxRetries,
      initialDelay: initialDelay,
      backoffMultiplier: backoffMultiplier,
      maxDelay: maxDelay,
      shouldRetry: shouldRetry,
      context: context,
    );
  }
}