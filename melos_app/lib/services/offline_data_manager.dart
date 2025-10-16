import 'package:flutter/foundation.dart';
import 'data_cache_service.dart';
import 'connectivity_service.dart';
import 'database_service.dart';
import '../models/user_model.dart';
import '../models/community_model.dart';
import '../models/music_profile_model.dart';

class OfflineDataManager extends ChangeNotifier {
  static final OfflineDataManager _instance = OfflineDataManager._internal();
  factory OfflineDataManager() => _instance;
  OfflineDataManager._internal();

  final ConnectivityService _connectivityService = ConnectivityService();
  final DatabaseService _databaseService = DatabaseService();
  
  bool _isInitialized = false;
  bool _isSyncing = false;
  DateTime? _lastSyncTime;
  
  bool get isInitialized => _isInitialized;
  bool get isSyncing => _isSyncing;
  DateTime? get lastSyncTime => _lastSyncTime;

  /// Initialize the offline data manager
  Future<void> initialize() async {
    if (_isInitialized) return;

    await DataCacheService.initialize();
    await _connectivityService.initialize();

    // Set up connectivity callbacks
    _connectivityService.addOnlineCallback(_onBackOnline);
    _connectivityService.addOfflineCallback(_onGoOffline);

    _isInitialized = true;
    debugPrint('OfflineDataManager initialized');
  }

  /// Called when device comes back online
  void _onBackOnline() {
    debugPrint('Back online - triggering data sync');
    syncDataWhenOnline();
  }

  /// Called when device goes offline
  void _onGoOffline() {
    debugPrint('Gone offline - switching to cached data');
    notifyListeners();
  }

  /// Sync data when online
  Future<void> syncDataWhenOnline() async {
    if (!_connectivityService.isOnline || _isSyncing) return;

    _isSyncing = true;
    notifyListeners();

    try {
      debugPrint('Starting data sync...');
      
      // Sync users data
      await _syncUsers();
      
      // Sync communities data
      await _syncCommunities();
      
      // Sync music profiles
      await _syncMusicProfiles();
      
      _lastSyncTime = DateTime.now();
      debugPrint('Data sync completed successfully');
      
    } catch (e) {
      debugPrint('Error during data sync: $e');
    } finally {
      _isSyncing = false;
      notifyListeners();
    }
  }

  /// Sync users data
  Future<void> _syncUsers() async {
    try {
      // This would typically get users based on current user's location/preferences
      // For now, we'll use a placeholder implementation
      final users = await _databaseService.getNearbyUsers('placeholder_user_id', 'placeholder_city', 0.0, 0.0); // Placeholder coordinates
      if (users.isNotEmpty) {
        await DataCacheService.cacheUsers(users);
        debugPrint('Cached ${users.length} users');
      }
    } catch (e) {
      debugPrint('Error syncing users: $e');
    }
  }

  /// Sync communities data
  Future<void> _syncCommunities() async {
    try {
      final communities = await _databaseService.getCommunities();
      if (communities.isNotEmpty) {
        await DataCacheService.cacheCommunities(communities);
        debugPrint('Cached ${communities.length} communities');
      }
    } catch (e) {
      debugPrint('Error syncing communities: $e');
    }
  }

  /// Sync music profiles
  Future<void> _syncMusicProfiles() async {
    try {
      // Get cached users to sync their music profiles
      final cachedUsers = DataCacheService.getCachedUsers();
      if (cachedUsers == null) return;

      final profiles = <String, MusicProfileModel>{};
      
      for (final user in cachedUsers.take(10)) { // Limit to avoid too many requests
        try {
          final profile = await _databaseService.getMusicProfile(user.id);
          if (profile != null) {
            profiles[user.id] = profile;
          }
        } catch (e) {
          debugPrint('Error getting music profile for ${user.id}: $e');
        }
      }

      if (profiles.isNotEmpty) {
        await DataCacheService.cacheMusicProfiles(profiles);
        debugPrint('Cached ${profiles.length} music profiles');
      }
    } catch (e) {
      debugPrint('Error syncing music profiles: $e');
    }
  }

  // Data retrieval methods with offline fallback

  /// Get users with offline fallback
  Future<List<UserModel>> getUsers({bool forceRefresh = false}) async {
    if (_connectivityService.isOnline && (forceRefresh || DataCacheService.isCacheExpired())) {
      try {
        await _syncUsers();
      } catch (e) {
        debugPrint('Failed to refresh users, using cache: $e');
      }
    }

    return DataCacheService.getCachedUsers() ?? [];
  }

  /// Get communities with offline fallback
  Future<List<CommunityModel>> getCommunities({bool forceRefresh = false}) async {
    if (_connectivityService.isOnline && (forceRefresh || DataCacheService.isCacheExpired())) {
      try {
        await _syncCommunities();
      } catch (e) {
        debugPrint('Failed to refresh communities, using cache: $e');
      }
    }

    return DataCacheService.getCachedCommunities() ?? [];
  }

  /// Get music profile with offline fallback
  Future<MusicProfileModel?> getMusicProfile(String userId, {bool forceRefresh = false}) async {
    if (_connectivityService.isOnline && (forceRefresh || DataCacheService.isCacheExpired())) {
      try {
        final profile = await _databaseService.getMusicProfile(userId);
        if (profile != null) {
          await DataCacheService.cacheMusicProfile(userId, profile);
          return profile;
        }
      } catch (e) {
        debugPrint('Failed to refresh music profile for $userId, using cache: $e');
      }
    }

    return DataCacheService.getCachedMusicProfile(userId);
  }

  /// Get current user with offline fallback
  Future<UserModel?> getCurrentUser({bool forceRefresh = false}) async {
    if (_connectivityService.isOnline && forceRefresh) {
      try {
        // This would typically get the current user from the database
        // For now, we'll return the cached version
        return DataCacheService.getCachedCurrentUser();
      } catch (e) {
        debugPrint('Failed to refresh current user, using cache: $e');
      }
    }

    return DataCacheService.getCachedCurrentUser();
  }

  // Cache management methods

  /// Clear all cached data
  Future<void> clearCache() async {
    await DataCacheService.clearAllCache();
    notifyListeners();
  }

  /// Get cache status information
  Map<String, dynamic> getCacheInfo() {
    final cacheStatus = DataCacheService.getCacheStatus();
    return {
      ...cacheStatus,
      'lastSyncTime': _lastSyncTime?.toIso8601String(),
      'isSyncing': _isSyncing,
      'isOnline': _connectivityService.isOnline,
      'networkStatus': _connectivityService.statusDisplayName,
    };
  }

  /// Force data refresh
  Future<void> forceRefresh() async {
    if (!_connectivityService.isOnline) {
      throw Exception('Cannot refresh data while offline');
    }

    await syncDataWhenOnline();
  }

  /// Check if data is available (either online or cached)
  bool isDataAvailable() {
    if (_connectivityService.isOnline) return true;
    
    final cacheStatus = DataCacheService.getCacheStatus();
    return cacheStatus['hasUsers'] == true || 
           cacheStatus['hasCommunities'] == true ||
           cacheStatus['hasCurrentUser'] == true;
  }

  /// Get data freshness status
  String getDataFreshnessStatus() {
    if (_connectivityService.isOnline) {
      return 'Live data';
    } else if (DataCacheService.isCacheExpired()) {
      return 'Offline - Data may be outdated';
    } else {
      return 'Offline - Recent data';
    }
  }

  // Methods for state management integration
  
  /// Get cached users (for feed provider integration)
  Future<List<UserModel>?> getCachedUsers() async {
    return DataCacheService.getCachedUsers();
  }

  /// Cache users (for feed provider integration)
  Future<void> cacheUsers(List<UserModel> users) async {
    await DataCacheService.cacheUsers(users);
  }

  /// Save current state (for state management integration)
  void saveCurrentState() {
    // Save current state to persistent storage
    // This is a placeholder implementation
    debugPrint('OfflineDataManager: Saving current state');
  }

  /// Sync offline data (for state management integration)
  Future<void> syncOfflineData() async {
    if (_connectivityService.isOnline) {
      await syncDataWhenOnline();
    }
  }

  /// Enable offline mode (for state management integration)
  void enableOfflineMode() {
    // Switch to offline mode
    debugPrint('OfflineDataManager: Enabling offline mode');
    notifyListeners();
  }

  /// Dispose of the manager
  @override
  void dispose() {
    _connectivityService.removeOnlineCallback(_onBackOnline);
    _connectivityService.removeOfflineCallback(_onGoOffline);
    super.dispose();
  }
}