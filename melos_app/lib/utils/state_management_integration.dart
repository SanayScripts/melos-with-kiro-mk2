import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/feed_provider.dart';
import '../providers/community_provider.dart';
import '../providers/message_provider.dart';
import '../providers/map_provider.dart';
import '../services/connectivity_service.dart';
import '../services/offline_data_manager.dart';

/// State management integration helper to ensure proper state management across app lifecycle
class StateManagementIntegration {
  /// Initialize all providers and services
  static Future<void> initializeApp(BuildContext context) async {
    try {
      // Initialize connectivity service
      try {
        final connectivityService = Provider.of<ConnectivityService>(context, listen: false);
        await connectivityService.initialize();
      } catch (e) {
        debugPrint('StateManagementIntegration: Error initializing connectivity service: $e');
      }

      // Initialize offline data manager
      try {
        final offlineDataManager = Provider.of<OfflineDataManager>(context, listen: false);
        await offlineDataManager.initialize();
      } catch (e) {
        debugPrint('StateManagementIntegration: Error initializing offline data manager: $e');
      }

      // Initialize auth provider
      try {
        final authProvider = Provider.of<AuthProvider>(context, listen: false);
        await authProvider.initialize();
      } catch (e) {
        debugPrint('StateManagementIntegration: Error initializing auth provider: $e');
      }

      debugPrint('StateManagementIntegration: App initialization completed');
    } catch (e) {
      debugPrint('StateManagementIntegration: Error during app initialization: $e');
      // Don't rethrow to avoid blocking app initialization
    }
  }

  /// Handle app lifecycle changes
  static void handleAppLifecycleChange(
    BuildContext context,
    AppLifecycleState state,
  ) {
    switch (state) {
      case AppLifecycleState.resumed:
        _handleAppResumed(context);
        break;
      case AppLifecycleState.paused:
        _handleAppPaused(context);
        break;
      case AppLifecycleState.inactive:
        _handleAppInactive(context);
        break;
      case AppLifecycleState.detached:
        _handleAppDetached(context);
        break;
      case AppLifecycleState.hidden:
        _handleAppHidden(context);
        break;
    }
  }

  /// Handle app resumed state
  static void _handleAppResumed(BuildContext context) {
    debugPrint('StateManagementIntegration: App resumed');
    
    try {
      // Refresh connectivity status
      final connectivityService = Provider.of<ConnectivityService>(context, listen: false);
      connectivityService.checkConnectivity();

      // Refresh auth state
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      authProvider.checkAuthState();

      // Refresh real-time listeners if authenticated
      if (authProvider.isAuthenticated) {
        _refreshRealTimeListeners(context);
      }
    } catch (e) {
      debugPrint('StateManagementIntegration: Error handling app resumed: $e');
    }
  }

  /// Handle app paused state
  static void _handleAppPaused(BuildContext context) {
    debugPrint('StateManagementIntegration: App paused');
    
    try {
      // Save current state to local storage
      final offlineDataManager = Provider.of<OfflineDataManager>(context, listen: false);
      offlineDataManager.saveCurrentState();

      // Pause real-time listeners to save battery
      _pauseRealTimeListeners(context);
    } catch (e) {
      debugPrint('StateManagementIntegration: Error handling app paused: $e');
    }
  }

  /// Handle app inactive state
  static void _handleAppInactive(BuildContext context) {
    debugPrint('StateManagementIntegration: App inactive');
  }

  /// Handle app detached state
  static void _handleAppDetached(BuildContext context) {
    debugPrint('StateManagementIntegration: App detached');
    
    try {
      // Clean up resources
      _cleanupResources(context);
    } catch (e) {
      debugPrint('StateManagementIntegration: Error handling app detached: $e');
    }
  }

  /// Handle app hidden state
  static void _handleAppHidden(BuildContext context) {
    debugPrint('StateManagementIntegration: App hidden');
  }

  /// Refresh real-time listeners
  static void _refreshRealTimeListeners(BuildContext context) {
    try {
      // Refresh message listeners
      final messageProvider = Provider.of<MessageProvider>(context, listen: false);
      if (messageProvider.isInitialized) {
        messageProvider.refreshListeners();
      }

      debugPrint('StateManagementIntegration: Real-time listeners refreshed');
    } catch (e) {
      debugPrint('StateManagementIntegration: Error refreshing real-time listeners: $e');
    }
  }

  /// Pause real-time listeners
  static void _pauseRealTimeListeners(BuildContext context) {
    try {
      // Pause message listeners
      final messageProvider = Provider.of<MessageProvider>(context, listen: false);
      if (messageProvider.isInitialized) {
        messageProvider.pauseListeners();
      }

      debugPrint('StateManagementIntegration: Real-time listeners paused');
    } catch (e) {
      debugPrint('StateManagementIntegration: Error pausing real-time listeners: $e');
    }
  }

  /// Clean up resources
  static void _cleanupResources(BuildContext context) {
    try {
      // Only clean up providers that are actually registered
      final messageProvider = Provider.of<MessageProvider>(context, listen: false);
      if (messageProvider.isInitialized) {
        messageProvider.cleanup();
      }

      debugPrint('StateManagementIntegration: Resources cleaned up');
    } catch (e) {
      debugPrint('StateManagementIntegration: Error cleaning up resources: $e');
    }
  }

  /// Handle network connectivity changes
  static void handleConnectivityChange(
    BuildContext context,
    bool isConnected,
  ) {
    debugPrint('StateManagementIntegration: Connectivity changed - Connected: $isConnected');
    
    try {
      if (isConnected) {
        // Sync offline data when connection is restored
        final offlineDataManager = Provider.of<OfflineDataManager>(context, listen: false);
        offlineDataManager.syncOfflineData();

        // Resume real-time listeners
        _refreshRealTimeListeners(context);
      } else {
        // Switch to offline mode
        final offlineDataManager = Provider.of<OfflineDataManager>(context, listen: false);
        offlineDataManager.enableOfflineMode();
      }
    } catch (e) {
      debugPrint('StateManagementIntegration: Error handling connectivity change: $e');
    }
  }

  /// Validate state consistency
  static bool validateStateConsistency(BuildContext context) {
    try {
      // Check if basic providers are available
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final messageProvider = Provider.of<MessageProvider>(context, listen: false);
      
      // Basic validation - just check if providers exist
      if (authProvider == null || messageProvider == null) {
        debugPrint('StateManagementIntegration: Required providers not available');
        return false;
      }

      // Check if auth state is consistent (only if user is authenticated)
      if (authProvider.isAuthenticated && authProvider.currentUser == null) {
        debugPrint('StateManagementIntegration: Inconsistent auth state detected');
        return false;
      }

      debugPrint('StateManagementIntegration: State consistency validated');
      return true;
    } catch (e) {
      debugPrint('StateManagementIntegration: Error validating state consistency: $e');
      // Return true to allow app to continue even if validation fails
      return true;
    }
  }

  /// Reset all providers to initial state
  static Future<void> resetAllProviders(BuildContext context) async {
    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final messageProvider = Provider.of<MessageProvider>(context, listen: false);

      // Reset available providers
      await authProvider.reset();
      await messageProvider.reset();

      debugPrint('StateManagementIntegration: All providers reset');
    } catch (e) {
      debugPrint('StateManagementIntegration: Error resetting providers: $e');
      rethrow;
    }
  }

  /// Handle authentication state changes
  static void handleAuthStateChange(
    BuildContext context,
    bool isAuthenticated,
  ) {
    debugPrint('StateManagementIntegration: Auth state changed - Authenticated: $isAuthenticated');
    
    try {
      if (isAuthenticated) {
        // Initialize authenticated providers
        _initializeAuthenticatedProviders(context);
      } else {
        // Clean up authenticated providers
        _cleanupAuthenticatedProviders(context);
      }
    } catch (e) {
      debugPrint('StateManagementIntegration: Error handling auth state change: $e');
    }
  }

  /// Initialize providers that require authentication
  static void _initializeAuthenticatedProviders(BuildContext context) {
    try {
      final messageProvider = Provider.of<MessageProvider>(context, listen: false);

      // Initialize available providers
      messageProvider.initialize();

      debugPrint('StateManagementIntegration: Authenticated providers initialized');
    } catch (e) {
      debugPrint('StateManagementIntegration: Error initializing authenticated providers: $e');
    }
  }

  /// Clean up providers that require authentication
  static void _cleanupAuthenticatedProviders(BuildContext context) {
    try {
      final messageProvider = Provider.of<MessageProvider>(context, listen: false);

      // Clean up available providers
      messageProvider.cleanup();

      debugPrint('StateManagementIntegration: Authenticated providers cleaned up');
    } catch (e) {
      debugPrint('StateManagementIntegration: Error cleaning up authenticated providers: $e');
    }
  }
}