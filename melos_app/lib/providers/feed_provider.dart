import 'package:flutter/foundation.dart';
import '../models/user_model.dart';
import '../models/spotify_models.dart';
import '../services/database_service.dart';
import '../services/music_data_service.dart';
import '../services/location_service.dart';
import '../services/offline_data_manager.dart';
import '../utils/app_utils.dart';
import '../utils/error_handler.dart';
import '../services/crash_reporting_service.dart';
import '../services/sample_data_service.dart';

/// Provider for managing home feed data and user matching logic
class FeedProvider extends ChangeNotifier {
  final DatabaseService _databaseService = DatabaseService();
  final MusicDataService _musicDataService = MusicDataService();
  final LocationService _locationService = LocationService();
  final OfflineDataManager _offlineDataManager = OfflineDataManager();

  List<UserModel> _allUsers = [];
  List<UserModel> _filteredUsers = [];
  Map<String, List<SpotifyArtist>> _userTopArtists = {};
  Map<String, int> _matchPercentages = {};
  
  bool _isLoading = false;
  bool _isRefreshing = false;
  String? _error;
  UserModel? _currentUser;

  // Getters
  List<UserModel> get filteredUsers => _filteredUsers;
  Map<String, List<SpotifyArtist>> get userTopArtists => _userTopArtists;
  Map<String, int> get matchPercentages => _matchPercentages;
  bool get isLoading => _isLoading;
  bool get isRefreshing => _isRefreshing;
  String? get error => _error;
  bool get hasError => _error != null;
  bool get isEmpty => _filteredUsers.isEmpty && !_isLoading;

  /// Initialize the feed with current user data
  Future<void> initialize(UserModel currentUser) async {
    _currentUser = currentUser;
    await loadFeed();
  }

  /// Load the initial feed data
  Future<void> loadFeed() async {
    if (_isLoading || _currentUser == null) return;
    
    _setLoading(true);
    _clearError();

    try {
      // Try to load from cache first
      final cachedUsers = await _offlineDataManager.getCachedUsers();
      if (cachedUsers != null && cachedUsers.isNotEmpty) {
        _allUsers = cachedUsers.where((user) => user.id != _currentUser!.id).toList();
        _calculateMatchPercentages();
        _filterAndSortUsers();
        notifyListeners(); // Show cached data immediately
      }

      // Get nearby users based on current user's location
      final nearbyUsers = await _databaseService.getNearbyUsers(
        _currentUser!.id,
        _currentUser!.city,
        _currentUser!.latitude,
        _currentUser!.longitude,
        radiusKm: 50.0, // 50km radius as per requirements
        limit: 20,
      );

      // Add sample users to the feed
      final sampleUsers = SampleDataService.getSampleUsers();
      _allUsers = [...nearbyUsers, ...sampleUsers];
      
      // Cache the users for offline access
      await _offlineDataManager.cacheUsers(_allUsers);
      
      // Load music data for all users
      await _loadMusicDataForUsers(_allUsers);
      
      // Calculate match percentages and filter users
      _calculateMatchPercentages();
      _filterAndSortUsers();
      
    } catch (e) {
      final errorMessage = ErrorHandler.getUserFriendlyMessage(e);
      _setError(errorMessage);
      
      CrashReportingService().recordError(
        e,
        StackTrace.current,
        context: 'FeedProvider.loadFeed',
        metadata: {'user_id': _currentUser?.id},
      );
      
      // Try to show cached data if available
      if (_allUsers.isEmpty) {
        final cachedUsers = await _offlineDataManager.getCachedUsers();
        if (cachedUsers != null && cachedUsers.isNotEmpty) {
          _allUsers = cachedUsers.where((user) => user.id != _currentUser!.id).toList();
          _calculateMatchPercentages();
          _filterAndSortUsers();
          _clearError(); // Clear error since we have cached data
        }
      }
    } finally {
      _setLoading(false);
    }
  }

  /// Refresh the feed data
  Future<void> refreshFeed() async {
    if (_isRefreshing || _currentUser == null) return;
    
    _setRefreshing(true);
    _clearError();

    try {
      // Get fresh user data
      final nearbyUsers = await _databaseService.getNearbyUsers(
        _currentUser!.id,
        _currentUser!.city,
        _currentUser!.latitude,
        _currentUser!.longitude,
        radiusKm: 50.0,
        limit: 20,
      );

      _allUsers = nearbyUsers;
      
      // Cache the fresh users
      await _offlineDataManager.cacheUsers(_allUsers);
      
      // Refresh music data
      await _loadMusicDataForUsers(_allUsers);
      
      // Recalculate matches
      _calculateMatchPercentages();
      _filterAndSortUsers();
      
    } catch (e) {
      _setError('Failed to refresh feed: ${e.toString()}');
    } finally {
      _setRefreshing(false);
    }
  }

  /// Load music data (top artists) for a list of users
  Future<void> _loadMusicDataForUsers(List<UserModel> users) async {
    _userTopArtists.clear();
    
    for (final user in users) {
      try {
        if (user.spotifyConnected) {
          final topArtists = await _musicDataService.getTopArtists(user.id);
          if (topArtists.isNotEmpty) {
            _userTopArtists[user.id] = topArtists.take(3).toList(); // Show top 3 in feed
          }
        }
      } catch (e) {
        // Continue if music data fails for individual users
        debugPrint('Failed to load music data for user ${user.id}: $e');
      }
    }
  }

  /// Calculate match percentages based on shared genres
  void _calculateMatchPercentages() {
    if (_currentUser == null) return;
    
    _matchPercentages.clear();
    
    for (final user in _allUsers) {
      final matchPercentage = AppUtils.calculateMatchPercentage(
        _currentUser!.genres,
        user.genres,
      );
      _matchPercentages[user.id] = matchPercentage;
    }
  }

  /// Filter users by location and sort by match percentage
  void _filterAndSortUsers() {
    if (_currentUser == null) {
      _filteredUsers = [];
      return;
    }

    // Filter users in the same city and within radius
    final filtered = _allUsers.where((user) {
      // Same city filter
      if (user.city.toLowerCase() != _currentUser!.city.toLowerCase()) {
        return false;
      }
      
      // Distance filter (50km radius)
      final distance = _locationService.calculateDistance(
        _currentUser!.latitude,
        _currentUser!.longitude,
        user.latitude,
        user.longitude,
      );
      
      return distance <= 50.0;
    }).toList();

    // Sort by match percentage (highest first)
    filtered.sort((a, b) {
      final matchA = _matchPercentages[a.id] ?? 0;
      final matchB = _matchPercentages[b.id] ?? 0;
      return matchB.compareTo(matchA);
    });

    // Take top 20 matches as per requirements
    _filteredUsers = filtered.take(20).toList();
    
    notifyListeners();
  }

  /// Get match percentage for a specific user
  int getMatchPercentage(String userId) {
    return _matchPercentages[userId] ?? 0;
  }

  /// Get top artists for a specific user
  List<SpotifyArtist> getTopArtists(String userId) {
    return _userTopArtists[userId] ?? [];
  }

  /// Set loading state
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  /// Set refreshing state
  void _setRefreshing(bool refreshing) {
    _isRefreshing = refreshing;
    notifyListeners();
  }

  /// Set error state
  void _setError(String error) {
    _error = error;
    notifyListeners();
  }

  /// Clear error state
  void _clearError() {
    _error = null;
    notifyListeners();
  }

  /// Clear all data
  void clear() {
    _allUsers.clear();
    _filteredUsers.clear();
    _userTopArtists.clear();
    _matchPercentages.clear();
    _currentUser = null;
    _error = null;
    _isLoading = false;
    _isRefreshing = false;
    notifyListeners();
  }

  // Methods for state management integration
  
  /// Reset provider state (for state management integration)
  Future<void> reset() async {
    clear();
  }

  /// Cleanup resources (for state management integration)
  void cleanup() {
    clear();
  }

  /// Check if provider is initialized
  bool get isInitialized => _currentUser != null;
}