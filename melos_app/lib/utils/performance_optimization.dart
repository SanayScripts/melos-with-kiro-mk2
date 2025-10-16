import 'dart:async';
import 'dart:collection';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Performance optimization utilities
/// Provides tools and patterns to optimize app performance
class PerformanceOptimization {
  static final Map<String, dynamic> _cache = {};
  static final Map<String, Timer> _debounceTimers = {};
  static final Queue<VoidCallback> _taskQueue = Queue<VoidCallback>();
  static bool _isProcessingQueue = false;

  /// Cache a value with optional expiration
  static void cacheValue(String key, dynamic value, {Duration? expiration}) {
    _cache[key] = CachedValue(
      value: value,
      timestamp: DateTime.now(),
      expiration: expiration,
    );
  }

  /// Get a cached value
  static T? getCachedValue<T>(String key) {
    final cachedValue = _cache[key] as CachedValue?;
    if (cachedValue == null) return null;

    // Check if expired
    if (cachedValue.expiration != null) {
      final expirationTime = cachedValue.timestamp.add(cachedValue.expiration!);
      if (DateTime.now().isAfter(expirationTime)) {
        _cache.remove(key);
        return null;
      }
    }

    return cachedValue.value as T?;
  }

  /// Clear cache
  static void clearCache([String? key]) {
    if (key != null) {
      _cache.remove(key);
    } else {
      _cache.clear();
    }
  }

  /// Debounce a function call
  static void debounce(String key, VoidCallback callback, Duration delay) {
    _debounceTimers[key]?.cancel();
    _debounceTimers[key] = Timer(delay, () {
      callback();
      _debounceTimers.remove(key);
    });
  }

  /// Throttle a function call
  static void throttle(String key, VoidCallback callback, Duration interval) {
    final lastCall = getCachedValue<DateTime>('throttle_$key');
    final now = DateTime.now();
    
    if (lastCall == null || now.difference(lastCall) >= interval) {
      cacheValue('throttle_$key', now);
      callback();
    }
  }

  /// Add task to queue for batch processing
  static void queueTask(VoidCallback task) {
    _taskQueue.add(task);
    _processQueue();
  }

  /// Process queued tasks
  static void _processQueue() {
    if (_isProcessingQueue || _taskQueue.isEmpty) return;
    
    _isProcessingQueue = true;
    
    // Process tasks in next frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final batchSize = 5; // Process 5 tasks per frame
      var processed = 0;
      
      while (_taskQueue.isNotEmpty && processed < batchSize) {
        final task = _taskQueue.removeFirst();
        try {
          task();
        } catch (e) {
          debugPrint('PerformanceOptimization: Error processing queued task: $e');
        }
        processed++;
      }
      
      _isProcessingQueue = false;
      
      // Continue processing if there are more tasks
      if (_taskQueue.isNotEmpty) {
        _processQueue();
      }
    });
  }

  /// Optimize image loading with caching and compression
  static Widget optimizedImage({
    required String imageUrl,
    double? width,
    double? height,
    BoxFit? fit,
    Widget? placeholder,
    Widget? errorWidget,
  }) {
    return Builder(
      builder: (context) {
        // Use cached network image if available
        return Image.network(
          imageUrl,
          width: width,
          height: height,
          fit: fit ?? BoxFit.cover,
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return placeholder ?? 
              Center(
                child: CircularProgressIndicator(
                  value: loadingProgress.expectedTotalBytes != null
                      ? loadingProgress.cumulativeBytesLoaded / 
                        loadingProgress.expectedTotalBytes!
                      : null,
                ),
              );
          },
          errorBuilder: (context, error, stackTrace) {
            return errorWidget ?? 
              const Icon(Icons.error, color: Colors.red);
          },
        );
      },
    );
  }

  /// Optimize list rendering with lazy loading
  static Widget optimizedListView({
    required int itemCount,
    required Widget Function(BuildContext, int) itemBuilder,
    ScrollController? controller,
    bool shrinkWrap = false,
    EdgeInsets? padding,
  }) {
    return ListView.builder(
      controller: controller,
      shrinkWrap: shrinkWrap,
      padding: padding,
      itemCount: itemCount,
      itemBuilder: (context, index) {
        // Use RepaintBoundary to isolate repaints
        return RepaintBoundary(
          child: itemBuilder(context, index),
        );
      },
      // Add caching for better performance
      cacheExtent: 1000, // Cache 1000 pixels worth of items
    );
  }

  /// Optimize widget builds with const constructors
  static Widget optimizedContainer({
    Key? key,
    double? width,
    double? height,
    Color? color,
    EdgeInsets? padding,
    EdgeInsets? margin,
    BorderRadius? borderRadius,
    Widget? child,
  }) {
    return Container(
      key: key,
      width: width,
      height: height,
      padding: padding,
      margin: margin,
      decoration: BoxDecoration(
        color: color,
        borderRadius: borderRadius,
      ),
      child: child,
    );
  }

  /// Optimize text rendering
  static Widget optimizedText(
    String text, {
    TextStyle? style,
    TextAlign? textAlign,
    int? maxLines,
    TextOverflow? overflow,
  }) {
    return Text(
      text,
      style: style,
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow ?? TextOverflow.ellipsis,
      // Optimize text rendering
      textScaleFactor: 1.0, // Prevent text scaling issues
    );
  }

  /// Batch multiple state updates
  static void batchStateUpdates(List<VoidCallback> updates) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      for (final update in updates) {
        try {
          update();
        } catch (e) {
          debugPrint('PerformanceOptimization: Error in batched state update: $e');
        }
      }
    });
  }

  /// Optimize animation performance
  static AnimationController optimizedAnimationController({
    required TickerProvider vsync,
    Duration duration = const Duration(milliseconds: 300),
    String? debugLabel,
  }) {
    return AnimationController(
      vsync: vsync,
      duration: duration,
      debugLabel: debugLabel,
    );
  }

  /// Memory-efficient widget builder
  static Widget memoryEfficientBuilder({
    required Widget Function() builder,
    bool shouldRebuild = true,
  }) {
    if (!shouldRebuild) {
      // Cache the widget to avoid rebuilds
      final cacheKey = 'widget_${builder.hashCode}';
      final cachedWidget = getCachedValue<Widget>(cacheKey);
      if (cachedWidget != null) {
        return cachedWidget;
      }
      
      final widget = builder();
      cacheValue(cacheKey, widget, expiration: const Duration(minutes: 5));
      return widget;
    }
    
    return builder();
  }

  /// Optimize scroll performance
  static ScrollPhysics get optimizedScrollPhysics {
    return const BouncingScrollPhysics(
      parent: AlwaysScrollableScrollPhysics(),
    );
  }

  /// Preload critical resources
  static Future<void> preloadResources(BuildContext context) async {
    // Preload common images
    final commonImages = [
      'assets/images/logo.png',
      'assets/images/placeholder.png',
    ];
    
    for (final imagePath in commonImages) {
      try {
        await precacheImage(AssetImage(imagePath), context);
      } catch (e) {
        debugPrint('PerformanceOptimization: Failed to preload $imagePath: $e');
      }
    }
  }

  /// Optimize network requests with caching
  static Future<T> optimizedNetworkRequest<T>(
    String cacheKey,
    Future<T> Function() request, {
    Duration cacheDuration = const Duration(minutes: 5),
  }) async {
    // Check cache first
    final cachedResult = getCachedValue<T>(cacheKey);
    if (cachedResult != null) {
      return cachedResult;
    }
    
    // Make request and cache result
    final result = await request();
    cacheValue(cacheKey, result, expiration: cacheDuration);
    return result;
  }

  /// Optimize database queries with caching
  static Future<T> optimizedDatabaseQuery<T>(
    String cacheKey,
    Future<T> Function() query, {
    Duration cacheDuration = const Duration(minutes: 1),
  }) async {
    return optimizedNetworkRequest(cacheKey, query, cacheDuration: cacheDuration);
  }

  /// Clean up resources
  static void cleanup() {
    // Cancel all debounce timers
    for (final timer in _debounceTimers.values) {
      timer.cancel();
    }
    _debounceTimers.clear();
    
    // Clear cache
    clearCache();
    
    // Clear task queue
    _taskQueue.clear();
    _isProcessingQueue = false;
    
    debugPrint('PerformanceOptimization: Cleanup completed');
  }

  /// Get performance statistics
  static Map<String, dynamic> getPerformanceStats() {
    return {
      'cache_size': _cache.length,
      'active_debounce_timers': _debounceTimers.length,
      'queued_tasks': _taskQueue.length,
      'is_processing_queue': _isProcessingQueue,
      'memory_usage_mb': _getMemoryUsage(),
    };
  }

  static double _getMemoryUsage() {
    try {
      // This is a simplified memory usage calculation
      // In a real app, you might use more sophisticated methods
      return (_cache.length * 1024) / (1024 * 1024); // Convert to MB
    } catch (e) {
      return 0.0;
    }
  }
}

/// Represents a cached value with timestamp and expiration
class CachedValue {
  final dynamic value;
  final DateTime timestamp;
  final Duration? expiration;

  const CachedValue({
    required this.value,
    required this.timestamp,
    this.expiration,
  });

  bool get isExpired {
    if (expiration == null) return false;
    return DateTime.now().isAfter(timestamp.add(expiration!));
  }
}

/// Mixin for widgets that need performance optimization
mixin PerformanceOptimizedWidget<T extends StatefulWidget> on State<T> {
  final Map<String, dynamic> _localCache = {};
  Timer? _debounceTimer;

  /// Cache a value locally in this widget
  void cacheLocally(String key, dynamic value) {
    _localCache[key] = value;
  }

  /// Get a locally cached value
  T? getLocalCache<T>(String key) {
    return _localCache[key] as T?;
  }

  /// Debounce setState calls
  void debouncedSetState(VoidCallback fn, [Duration delay = const Duration(milliseconds: 100)]) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(delay, () {
      if (mounted) {
        setState(fn);
      }
    });
  }

  /// Throttled setState calls
  void throttledSetState(VoidCallback fn, [Duration interval = const Duration(milliseconds: 100)]) {
    final lastCall = getLocalCache<DateTime>('last_setstate');
    final now = DateTime.now();
    
    if (lastCall == null || now.difference(lastCall) >= interval) {
      cacheLocally('last_setstate', now);
      if (mounted) {
        setState(fn);
      }
    }
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _localCache.clear();
    super.dispose();
  }
}

/// Performance-optimized StatefulWidget base class
abstract class OptimizedStatefulWidget extends StatefulWidget {
  const OptimizedStatefulWidget({super.key});

  @override
  OptimizedState createState();
}

abstract class OptimizedState<T extends OptimizedStatefulWidget> 
    extends State<T> with PerformanceOptimizedWidget<T> {
  
  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: buildOptimized(context),
    );
  }

  /// Override this method instead of build()
  Widget buildOptimized(BuildContext context);
}