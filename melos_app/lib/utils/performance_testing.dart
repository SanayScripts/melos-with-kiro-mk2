import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Performance testing and optimization utilities
/// Provides tools to measure and optimize app performance
class PerformanceTesting {
  static final Map<String, Stopwatch> _timers = {};
  static final List<PerformanceMetric> _metrics = [];
  static bool _isEnabled = kDebugMode;

  /// Enable or disable performance testing
  static void setEnabled(bool enabled) {
    _isEnabled = enabled;
  }

  /// Start timing an operation
  static void startTimer(String operationName) {
    if (!_isEnabled) return;
    
    _timers[operationName] = Stopwatch()..start();
    debugPrint('PerformanceTesting: Started timing $operationName');
  }

  /// Stop timing an operation and record the result
  static void stopTimer(String operationName) {
    if (!_isEnabled) return;
    
    final timer = _timers[operationName];
    if (timer != null) {
      timer.stop();
      final duration = timer.elapsedMilliseconds;
      
      _metrics.add(PerformanceMetric(
        operationName: operationName,
        duration: duration,
        timestamp: DateTime.now(),
      ));
      
      debugPrint('PerformanceTesting: $operationName took ${duration}ms');
      _timers.remove(operationName);
    }
  }

  /// Measure the performance of a function
  static Future<T> measureAsync<T>(
    String operationName,
    Future<T> Function() operation,
  ) async {
    if (!_isEnabled) return await operation();
    
    startTimer(operationName);
    try {
      final result = await operation();
      stopTimer(operationName);
      return result;
    } catch (e) {
      stopTimer(operationName);
      rethrow;
    }
  }

  /// Measure the performance of a synchronous function
  static T measureSync<T>(
    String operationName,
    T Function() operation,
  ) {
    if (!_isEnabled) return operation();
    
    startTimer(operationName);
    try {
      final result = operation();
      stopTimer(operationName);
      return result;
    } catch (e) {
      stopTimer(operationName);
      rethrow;
    }
  }

  /// Get all recorded metrics
  static List<PerformanceMetric> getMetrics() {
    return List.unmodifiable(_metrics);
  }

  /// Get metrics for a specific operation
  static List<PerformanceMetric> getMetricsForOperation(String operationName) {
    return _metrics.where((m) => m.operationName == operationName).toList();
  }

  /// Get average duration for an operation
  static double getAverageDuration(String operationName) {
    final operationMetrics = getMetricsForOperation(operationName);
    if (operationMetrics.isEmpty) return 0.0;
    
    final totalDuration = operationMetrics.fold<int>(
      0,
      (sum, metric) => sum + metric.duration,
    );
    
    return totalDuration / operationMetrics.length;
  }

  /// Clear all metrics
  static void clearMetrics() {
    _metrics.clear();
    debugPrint('PerformanceTesting: Cleared all metrics');
  }

  /// Generate a performance report
  static String generateReport() {
    if (_metrics.isEmpty) {
      return 'No performance metrics recorded';
    }

    final buffer = StringBuffer();
    buffer.writeln('Performance Report');
    buffer.writeln('==================');
    buffer.writeln('Total operations: ${_metrics.length}');
    buffer.writeln();

    // Group metrics by operation name
    final groupedMetrics = <String, List<PerformanceMetric>>{};
    for (final metric in _metrics) {
      groupedMetrics.putIfAbsent(metric.operationName, () => []).add(metric);
    }

    // Generate report for each operation
    for (final entry in groupedMetrics.entries) {
      final operationName = entry.key;
      final metrics = entry.value;
      
      final durations = metrics.map((m) => m.duration).toList();
      durations.sort();
      
      final min = durations.first;
      final max = durations.last;
      final avg = durations.fold<int>(0, (sum, d) => sum + d) / durations.length;
      final median = durations[durations.length ~/ 2];
      
      buffer.writeln('Operation: $operationName');
      buffer.writeln('  Count: ${metrics.length}');
      buffer.writeln('  Min: ${min}ms');
      buffer.writeln('  Max: ${max}ms');
      buffer.writeln('  Avg: ${avg.toStringAsFixed(2)}ms');
      buffer.writeln('  Median: ${median}ms');
      buffer.writeln();
    }

    return buffer.toString();
  }

  /// Test app launch time
  static Future<void> testAppLaunchTime() async {
    if (!_isEnabled) return;
    
    startTimer('app_launch');
    
    // Simulate app initialization
    await Future.delayed(const Duration(milliseconds: 100));
    
    stopTimer('app_launch');
  }

  /// Test screen transition time
  static void testScreenTransition(String fromScreen, String toScreen) {
    if (!_isEnabled) return;
    
    final operationName = 'screen_transition_${fromScreen}_to_$toScreen';
    startTimer(operationName);
    
    // The timer should be stopped when the transition completes
    // This would typically be called from the destination screen's initState
  }

  /// Test scrolling performance
  static void testScrollingPerformance(String screenName) {
    if (!_isEnabled) return;
    
    final operationName = 'scrolling_$screenName';
    startTimer(operationName);
    
    // This would be stopped after a scroll operation completes
  }

  /// Test image loading performance
  static Future<void> testImageLoading(String imageUrl) async {
    if (!_isEnabled) return;
    
    await measureAsync('image_loading', () async {
      // Simulate image loading
      await Future.delayed(const Duration(milliseconds: 200));
    });
  }

  /// Test database operation performance
  static Future<T> testDatabaseOperation<T>(
    String operationName,
    Future<T> Function() operation,
  ) async {
    if (!_isEnabled) return await operation();
    
    return await measureAsync('db_$operationName', operation);
  }

  /// Test network request performance
  static Future<T> testNetworkRequest<T>(
    String requestName,
    Future<T> Function() request,
  ) async {
    if (!_isEnabled) return await request();
    
    return await measureAsync('network_$requestName', request);
  }

  /// Monitor memory usage
  static Future<void> monitorMemoryUsage() async {
    if (!_isEnabled) return;
    
    try {
      final info = await ProcessInfo.currentRss;
      debugPrint('PerformanceTesting: Current memory usage: ${info ~/ 1024 ~/ 1024}MB');
    } catch (e) {
      debugPrint('PerformanceTesting: Could not get memory usage: $e');
    }
  }

  /// Test widget build performance
  static Widget measureWidgetBuild(
    String widgetName,
    Widget Function() builder,
  ) {
    if (!_isEnabled) return builder();
    
    return Builder(
      builder: (context) {
        return measureSync('widget_build_$widgetName', builder);
      },
    );
  }

  /// Validate performance thresholds
  static List<String> validatePerformanceThresholds() {
    final issues = <String>[];
    
    // Check app launch time (should be < 3000ms)
    final launchMetrics = getMetricsForOperation('app_launch');
    if (launchMetrics.isNotEmpty) {
      final avgLaunchTime = getAverageDuration('app_launch');
      if (avgLaunchTime > 3000) {
        issues.add('App launch time is too slow: ${avgLaunchTime.toStringAsFixed(2)}ms (should be < 3000ms)');
      }
    }

    // Check screen transitions (should be < 2000ms)
    for (final metric in _metrics) {
      if (metric.operationName.startsWith('screen_transition_')) {
        if (metric.duration > 2000) {
          issues.add('Screen transition is too slow: ${metric.operationName} took ${metric.duration}ms (should be < 2000ms)');
        }
      }
    }

    // Check image loading (should be < 5000ms)
    final imageMetrics = getMetricsForOperation('image_loading');
    if (imageMetrics.isNotEmpty) {
      final avgImageLoading = getAverageDuration('image_loading');
      if (avgImageLoading > 5000) {
        issues.add('Image loading is too slow: ${avgImageLoading.toStringAsFixed(2)}ms (should be < 5000ms)');
      }
    }

    // Check database operations (should be < 1000ms)
    for (final metric in _metrics) {
      if (metric.operationName.startsWith('db_')) {
        if (metric.duration > 1000) {
          issues.add('Database operation is too slow: ${metric.operationName} took ${metric.duration}ms (should be < 1000ms)');
        }
      }
    }

    return issues;
  }

  /// Export metrics to JSON
  static Map<String, dynamic> exportMetricsToJson() {
    return {
      'timestamp': DateTime.now().toIso8601String(),
      'total_metrics': _metrics.length,
      'metrics': _metrics.map((m) => m.toJson()).toList(),
      'summary': _generateSummary(),
    };
  }

  static Map<String, dynamic> _generateSummary() {
    final groupedMetrics = <String, List<PerformanceMetric>>{};
    for (final metric in _metrics) {
      groupedMetrics.putIfAbsent(metric.operationName, () => []).add(metric);
    }

    final summary = <String, dynamic>{};
    for (final entry in groupedMetrics.entries) {
      final operationName = entry.key;
      final metrics = entry.value;
      final durations = metrics.map((m) => m.duration).toList();
      durations.sort();

      summary[operationName] = {
        'count': metrics.length,
        'min': durations.first,
        'max': durations.last,
        'avg': durations.fold<int>(0, (sum, d) => sum + d) / durations.length,
        'median': durations[durations.length ~/ 2],
      };
    }

    return summary;
  }
}

/// Represents a single performance metric
class PerformanceMetric {
  final String operationName;
  final int duration; // in milliseconds
  final DateTime timestamp;

  const PerformanceMetric({
    required this.operationName,
    required this.duration,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() {
    return {
      'operation_name': operationName,
      'duration_ms': duration,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  @override
  String toString() {
    return 'PerformanceMetric(operation: $operationName, duration: ${duration}ms, timestamp: $timestamp)';
  }
}

/// Widget to display performance metrics in debug mode
class PerformanceOverlay extends StatefulWidget {
  final Widget child;

  const PerformanceOverlay({
    super.key,
    required this.child,
  });

  @override
  State<PerformanceOverlay> createState() => _PerformanceOverlayState();
}

class _PerformanceOverlayState extends State<PerformanceOverlay> {
  bool _showOverlay = false;
  Timer? _updateTimer;

  @override
  void initState() {
    super.initState();
    if (kDebugMode) {
      _updateTimer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted) setState(() {});
      });
    }
  }

  @override
  void dispose() {
    _updateTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!kDebugMode) return widget.child;

    return Stack(
      children: [
        widget.child,
        if (_showOverlay)
          Positioned(
            top: 100,
            right: 10,
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.8),
                borderRadius: BorderRadius.circular(8),
              ),
              constraints: const BoxConstraints(maxWidth: 300),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Performance Metrics',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Total operations: ${PerformanceTesting.getMetrics().length}',
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                  ),
                  const SizedBox(height: 4),
                  ...PerformanceTesting.getMetrics()
                      .take(5)
                      .map((metric) => Text(
                            '${metric.operationName}: ${metric.duration}ms',
                            style: const TextStyle(color: Colors.white, fontSize: 10),
                          )),
                ],
              ),
            ),
          ),
        Positioned(
          top: 50,
          right: 10,
          child: FloatingActionButton.small(
            onPressed: () {
              setState(() {
                _showOverlay = !_showOverlay;
              });
            },
            backgroundColor: Colors.blue,
            child: const Icon(Icons.speed, size: 16),
          ),
        ),
      ],
    );
  }
}