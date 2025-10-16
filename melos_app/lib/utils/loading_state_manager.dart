import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Manages loading states for different operations throughout the app
class LoadingStateManager extends ChangeNotifier {
  static final LoadingStateManager _instance = LoadingStateManager._internal();
  factory LoadingStateManager() => _instance;
  LoadingStateManager._internal();

  final Map<String, LoadingState> _loadingStates = {};
  final Map<String, String> _loadingMessages = {};
  final Map<String, double> _loadingProgress = {};

  /// Get loading state for a specific operation
  LoadingState getLoadingState(String operation) {
    return _loadingStates[operation] ?? LoadingState.idle;
  }

  /// Get loading message for a specific operation
  String? getLoadingMessage(String operation) {
    return _loadingMessages[operation];
  }

  /// Get loading progress for a specific operation (0.0 to 1.0)
  double? getLoadingProgress(String operation) {
    return _loadingProgress[operation];
  }

  /// Check if any operation is loading
  bool get isAnyLoading {
    return _loadingStates.values.any((state) => state == LoadingState.loading);
  }

  /// Check if a specific operation is loading
  bool isLoading(String operation) {
    return _loadingStates[operation] == LoadingState.loading;
  }

  /// Check if a specific operation has an error
  bool hasError(String operation) {
    return _loadingStates[operation] == LoadingState.error;
  }

  /// Check if a specific operation is successful
  bool isSuccess(String operation) {
    return _loadingStates[operation] == LoadingState.success;
  }

  /// Set loading state for an operation
  void setLoading(String operation, {String? message}) {
    _loadingStates[operation] = LoadingState.loading;
    if (message != null) {
      _loadingMessages[operation] = message;
    }
    notifyListeners();
  }

  /// Set success state for an operation
  void setSuccess(String operation, {String? message}) {
    _loadingStates[operation] = LoadingState.success;
    if (message != null) {
      _loadingMessages[operation] = message;
    }
    _loadingProgress.remove(operation);
    notifyListeners();
  }

  /// Set error state for an operation
  void setError(String operation, {String? message}) {
    _loadingStates[operation] = LoadingState.error;
    if (message != null) {
      _loadingMessages[operation] = message;
    }
    _loadingProgress.remove(operation);
    notifyListeners();
  }

  /// Set idle state for an operation
  void setIdle(String operation) {
    _loadingStates[operation] = LoadingState.idle;
    _loadingMessages.remove(operation);
    _loadingProgress.remove(operation);
    notifyListeners();
  }

  /// Update loading progress for an operation
  void updateProgress(String operation, double progress, {String? message}) {
    _loadingStates[operation] = LoadingState.loading;
    _loadingProgress[operation] = progress.clamp(0.0, 1.0);
    if (message != null) {
      _loadingMessages[operation] = message;
    }
    notifyListeners();
  }

  /// Clear all loading states
  void clearAll() {
    _loadingStates.clear();
    _loadingMessages.clear();
    _loadingProgress.clear();
    notifyListeners();
  }

  /// Clear specific operation
  void clear(String operation) {
    _loadingStates.remove(operation);
    _loadingMessages.remove(operation);
    _loadingProgress.remove(operation);
    notifyListeners();
  }

  /// Execute an operation with automatic loading state management
  Future<T> executeWithLoading<T>(
    String operation,
    Future<T> Function() task, {
    String? loadingMessage,
    String? successMessage,
    String? errorMessage,
    bool clearOnComplete = true,
  }) async {
    try {
      setLoading(operation, message: loadingMessage);
      final result = await task();
      
      if (successMessage != null) {
        setSuccess(operation, message: successMessage);
        // Auto-clear success state after a delay
        if (clearOnComplete) {
          Future.delayed(const Duration(seconds: 2), () {
            clear(operation);
          });
        }
      } else if (clearOnComplete) {
        clear(operation);
      }
      
      return result;
    } catch (error) {
      setError(operation, message: errorMessage ?? error.toString());
      rethrow;
    }
  }

  /// Execute an operation with progress tracking
  Future<T> executeWithProgress<T>(
    String operation,
    Future<T> Function(void Function(double progress, String? message) updateProgress) task, {
    String? initialMessage,
    String? successMessage,
    String? errorMessage,
    bool clearOnComplete = true,
  }) async {
    try {
      setLoading(operation, message: initialMessage);
      
      final result = await task((progress, message) {
        updateProgress(operation, progress, message: message);
      });
      
      if (successMessage != null) {
        setSuccess(operation, message: successMessage);
        if (clearOnComplete) {
          Future.delayed(const Duration(seconds: 2), () {
            clear(operation);
          });
        }
      } else if (clearOnComplete) {
        clear(operation);
      }
      
      return result;
    } catch (error) {
      setError(operation, message: errorMessage ?? error.toString());
      rethrow;
    }
  }

  /// Get all current loading operations
  List<String> get activeOperations {
    return _loadingStates.entries
        .where((entry) => entry.value == LoadingState.loading)
        .map((entry) => entry.key)
        .toList();
  }

  /// Get all operations with errors
  List<String> get errorOperations {
    return _loadingStates.entries
        .where((entry) => entry.value == LoadingState.error)
        .map((entry) => entry.key)
        .toList();
  }

  /// Get all successful operations
  List<String> get successOperations {
    return _loadingStates.entries
        .where((entry) => entry.value == LoadingState.success)
        .map((entry) => entry.key)
        .toList();
  }
}

/// Enum for different loading states
enum LoadingState {
  idle,
  loading,
  success,
  error,
}

/// Common operation names used throughout the app
class LoadingOperations {
  static const String login = 'login';
  static const String signup = 'signup';
  static const String logout = 'logout';
  static const String loadFeed = 'load_feed';
  static const String refreshFeed = 'refresh_feed';
  static const String loadProfile = 'load_profile';
  static const String updateProfile = 'update_profile';
  static const String uploadImage = 'upload_image';
  static const String sendMessage = 'send_message';
  static const String loadMessages = 'load_messages';
  static const String loadCommunities = 'load_communities';
  static const String createCommunity = 'create_community';
  static const String joinCommunity = 'join_community';
  static const String leaveCommunity = 'leave_community';
  static const String createPost = 'create_post';
  static const String loadPosts = 'load_posts';
  static const String connectSpotify = 'connect_spotify';
  static const String refreshSpotifyData = 'refresh_spotify_data';
  static const String loadMap = 'load_map';
  static const String updateLocation = 'update_location';
  static const String deleteAccount = 'delete_account';
}

/// Mixin for easy loading state management in widgets
mixin LoadingStateMixin<T extends StatefulWidget> on State<T> {
  final LoadingStateManager _loadingManager = LoadingStateManager();

  LoadingStateManager get loadingManager => _loadingManager;

  /// Execute an operation with loading state
  Future<R> executeWithLoading<R>(
    String operation,
    Future<R> Function() task, {
    String? loadingMessage,
    String? successMessage,
    String? errorMessage,
    bool clearOnComplete = true,
  }) {
    return _loadingManager.executeWithLoading(
      operation,
      task,
      loadingMessage: loadingMessage,
      successMessage: successMessage,
      errorMessage: errorMessage,
      clearOnComplete: clearOnComplete,
    );
  }

  /// Execute an operation with progress tracking
  Future<R> executeWithProgress<R>(
    String operation,
    Future<R> Function(void Function(double progress, String? message) updateProgress) task, {
    String? initialMessage,
    String? successMessage,
    String? errorMessage,
    bool clearOnComplete = true,
  }) {
    return _loadingManager.executeWithProgress(
      operation,
      task,
      initialMessage: initialMessage,
      successMessage: successMessage,
      errorMessage: errorMessage,
      clearOnComplete: clearOnComplete,
    );
  }

  /// Check if operation is loading
  bool isLoading(String operation) => _loadingManager.isLoading(operation);

  /// Check if operation has error
  bool hasError(String operation) => _loadingManager.hasError(operation);

  /// Check if operation is successful
  bool isSuccess(String operation) => _loadingManager.isSuccess(operation);

  /// Get loading message
  String? getLoadingMessage(String operation) => _loadingManager.getLoadingMessage(operation);

  /// Get loading progress
  double? getLoadingProgress(String operation) => _loadingManager.getLoadingProgress(operation);

  /// Clear operation state
  void clearLoadingState(String operation) => _loadingManager.clear(operation);
}