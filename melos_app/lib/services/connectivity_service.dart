import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

enum NetworkStatus {
  online,
  offline,
  unknown,
}

class ConnectivityService extends ChangeNotifier {
  static final ConnectivityService _instance = ConnectivityService._internal();
  factory ConnectivityService() => _instance;
  ConnectivityService._internal();

  final Connectivity _connectivity = Connectivity();
  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;
  
  NetworkStatus _networkStatus = NetworkStatus.unknown;
  bool _isInitialized = false;

  NetworkStatus get networkStatus => _networkStatus;
  bool get isOnline => _networkStatus == NetworkStatus.online;
  bool get isOffline => _networkStatus == NetworkStatus.offline;
  bool get isInitialized => _isInitialized;

  /// Initialize the connectivity service
  Future<void> initialize() async {
    if (_isInitialized) return;

    // Check initial connectivity
    await _updateNetworkStatus();
    
    // Listen for connectivity changes
    _connectivitySubscription = _connectivity.onConnectivityChanged.listen(
      _onConnectivityChanged,
      onError: (error) {
        debugPrint('Connectivity error: $error');
        _updateNetworkStatus(NetworkStatus.unknown);
      },
    );

    _isInitialized = true;
  }

  /// Handle connectivity changes
  void _onConnectivityChanged(List<ConnectivityResult> results) {
    _updateNetworkStatus();
  }

  /// Update network status based on current connectivity
  Future<void> _updateNetworkStatus([NetworkStatus? status]) async {
    NetworkStatus newStatus;
    
    if (status != null) {
      newStatus = status;
    } else {
      try {
        final List<ConnectivityResult> results = await _connectivity.checkConnectivity();
        newStatus = _determineNetworkStatus(results);
      } catch (e) {
        debugPrint('Error checking connectivity: $e');
        newStatus = NetworkStatus.unknown;
      }
    }

    if (_networkStatus != newStatus) {
      final previousStatus = _networkStatus;
      _networkStatus = newStatus;
      
      debugPrint('Network status changed: ${previousStatus.name} -> ${newStatus.name}');
      
      // Notify listeners about the change
      notifyListeners();
      
      // Trigger callbacks for specific status changes
      if (previousStatus == NetworkStatus.offline && newStatus == NetworkStatus.online) {
        _onBackOnline();
      } else if (previousStatus == NetworkStatus.online && newStatus == NetworkStatus.offline) {
        _onGoOffline();
      }
    }
  }

  /// Determine network status from connectivity results
  NetworkStatus _determineNetworkStatus(List<ConnectivityResult> results) {
    if (results.isEmpty) {
      return NetworkStatus.offline;
    }

    // Check if any connection type indicates online status
    for (final result in results) {
      switch (result) {
        case ConnectivityResult.wifi:
        case ConnectivityResult.mobile:
        case ConnectivityResult.ethernet:
          return NetworkStatus.online;
        case ConnectivityResult.none:
          continue; // Check other results
        default:
          continue; // Unknown connection type, check others
      }
    }

    return NetworkStatus.offline;
  }

  /// Called when device comes back online
  void _onBackOnline() {
    debugPrint('Device is back online');
    // Trigger data refresh or sync operations
    _onlineCallbacks.forEach((callback) => callback());
  }

  /// Called when device goes offline
  void _onGoOffline() {
    debugPrint('Device went offline');
    // Handle offline state
    _offlineCallbacks.forEach((callback) => callback());
  }

  // Callback management
  final List<VoidCallback> _onlineCallbacks = [];
  final List<VoidCallback> _offlineCallbacks = [];

  /// Add callback for when device comes online
  void addOnlineCallback(VoidCallback callback) {
    _onlineCallbacks.add(callback);
  }

  /// Add callback for when device goes offline
  void addOfflineCallback(VoidCallback callback) {
    _offlineCallbacks.add(callback);
  }

  /// Remove online callback
  void removeOnlineCallback(VoidCallback callback) {
    _onlineCallbacks.remove(callback);
  }

  /// Remove offline callback
  void removeOfflineCallback(VoidCallback callback) {
    _offlineCallbacks.remove(callback);
  }

  /// Check if device has internet connectivity (more thorough check)
  Future<bool> hasInternetConnection() async {
    try {
      final results = await _connectivity.checkConnectivity();
      return _determineNetworkStatus(results) == NetworkStatus.online;
    } catch (e) {
      debugPrint('Error checking internet connection: $e');
      return false;
    }
  }

  /// Get detailed connectivity information
  Future<Map<String, dynamic>> getConnectivityInfo() async {
    try {
      final results = await _connectivity.checkConnectivity();
      return {
        'status': _networkStatus.name,
        'isOnline': isOnline,
        'isOffline': isOffline,
        'connections': results.map((r) => r.name).toList(),
        'timestamp': DateTime.now().toIso8601String(),
      };
    } catch (e) {
      return {
        'status': 'error',
        'error': e.toString(),
        'timestamp': DateTime.now().toIso8601String(),
      };
    }
  }

  /// Dispose of the service
  @override
  void dispose() {
    _connectivitySubscription?.cancel();
    _onlineCallbacks.clear();
    _offlineCallbacks.clear();
    super.dispose();
  }

  /// Force refresh network status
  Future<void> refreshNetworkStatus() async {
    await _updateNetworkStatus();
  }
}

/// Extension to provide easy access to connectivity service
extension ConnectivityServiceExtension on ConnectivityService {
  /// Show network status as a user-friendly string
  String get statusDisplayName {
    switch (_networkStatus) {
      case NetworkStatus.online:
        return 'Online';
      case NetworkStatus.offline:
        return 'Offline';
      case NetworkStatus.unknown:
        return 'Unknown';
    }
  }

  /// Get network status color for UI
  Color get statusColor {
    switch (_networkStatus) {
      case NetworkStatus.online:
        return const Color(0xFF4CAF50); // Green
      case NetworkStatus.offline:
        return const Color(0xFFF44336); // Red
      case NetworkStatus.unknown:
        return const Color(0xFFFF9800); // Orange
    }
  }

  /// Check connectivity (for state management integration)
  Future<void> checkConnectivity() async {
    final result = await _connectivity.checkConnectivity();
    _updateNetworkStatus(result.first);
  }

  /// Update network status from connectivity result
  void _updateNetworkStatus(ConnectivityResult result) {
    NetworkStatus newStatus;
    switch (result) {
      case ConnectivityResult.wifi:
      case ConnectivityResult.mobile:
      case ConnectivityResult.ethernet:
        newStatus = NetworkStatus.online;
        break;
      case ConnectivityResult.none:
        newStatus = NetworkStatus.offline;
        break;
      default:
        newStatus = NetworkStatus.unknown;
        break;
    }

    if (_networkStatus != newStatus) {
      final wasOnline = _networkStatus == NetworkStatus.online;
      final isNowOnline = newStatus == NetworkStatus.online;
      
      _networkStatus = newStatus;
      notifyListeners();

      // Trigger callbacks
      if (!wasOnline && isNowOnline) {
        _onBackOnline();
      } else if (wasOnline && !isNowOnline) {
        _onGoOffline();
      }
    }
  }
}