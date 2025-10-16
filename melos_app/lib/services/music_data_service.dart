import 'dart:async';
import 'dart:developer' as developer;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/music_profile_model.dart';
import '../models/spotify_models.dart';
import '../services/database_service.dart';
import '../services/spotify_service.dart';
import '../utils/constants.dart';

/// Service for managing music data with caching and automatic refresh logic
class MusicDataService {
  static final MusicDataService _instance = MusicDataService._internal();
  factory MusicDataService() => _instance;
  MusicDataService._internal();

  final SpotifyService _spotifyService = SpotifyService();
  final DatabaseService _databaseService = DatabaseService();
  
  // Cache keys for SharedPreferences
  static const String _lastRefreshKey = 'music_data_last_refresh';
  static const String _refreshInProgressKey = 'music_data_refresh_in_progress';
  
  // Stream controllers for real-time updates
  final StreamController<MusicProfileModel?> _musicProfileController = 
      StreamController<MusicProfileModel?>.broadcast();
  
  Stream<MusicProfileModel?> get musicProfileStream => _musicProfileController.stream;

  /// Gets music profile for a user with automatic refresh logic
  Future<MusicProfileModel?> getMusicProfile(String userId, {bool forceRefresh = false}) async {
    try {
      // Get existing profile from Firestore
      MusicProfileModel? profile = await _databaseService.getMusicProfile(userId);
      
      // Check if refresh is needed
      final needsRefresh = forceRefresh || 
          profile == null || 
          profile.needsRefresh() || 
          await _shouldRefreshBasedOnCache();
      
      if (needsRefresh && await _canRefresh()) {
        profile = await _refreshMusicData(userId, existingProfile: profile);
      }
      
      // Emit updated profile to stream
      _musicProfileController.add(profile);
      
      return profile;
    } catch (e) {
      developer.log('Error getting music profile: $e', name: 'MusicDataService');
      
      // Return existing profile if refresh fails
      final existingProfile = await _databaseService.getMusicProfile(userId);
      _musicProfileController.add(existingProfile);
      return existingProfile;
    }
  }

  /// Refreshes music data from Spotify API with error handling and rate limiting
  Future<MusicProfileModel?> _refreshMusicData(String userId, {MusicProfileModel? existingProfile}) async {
    try {
      // Mark refresh as in progress
      await _setRefreshInProgress(true);
      
      // Check if user has Spotify connected
      final spotifyUserId = await _spotifyService.getStoredUserId();
      if (spotifyUserId == null) {
        developer.log('No Spotify user ID found for user $userId', name: 'MusicDataService');
        return existingProfile;
      }
      
      // Get valid access token (automatically refreshes if needed)
      final accessToken = await _spotifyService.getValidAccessToken();
      
      // Fetch data from Spotify API with retry logic
      final topArtists = await _fetchTopArtistsWithRetry(accessToken);
      final recentTracks = await _fetchRecentTracksWithRetry(accessToken);
      
      // Create updated music profile
      final updatedProfile = MusicProfileModel(
        userId: userId,
        topArtists: topArtists,
        recentTracks: recentTracks,
        lastUpdated: DateTime.now(),
      );
      
      // Validate and save to Firestore
      if (updatedProfile.isValid()) {
        await _databaseService.createOrUpdateMusicProfile(updatedProfile);
        await _updateLastRefreshTime();
        
        developer.log('Successfully refreshed music data for user $userId', name: 'MusicDataService');
        return updatedProfile;
      } else {
        throw Exception('Invalid music profile data');
      }
      
    } catch (e) {
      developer.log('Failed to refresh music data: $e', name: 'MusicDataService');
      
      // Handle specific Spotify API errors
      if (e.toString().contains('401') || e.toString().contains('Token')) {
        await _handleTokenError();
      } else if (e.toString().contains('429')) {
        await _handleRateLimitError();
      }
      
      // Return existing profile as fallback
      return existingProfile;
    } finally {
      await _setRefreshInProgress(false);
    }
  }

  /// Fetches top artists with retry logic and error handling
  Future<List<SpotifyArtist>> _fetchTopArtistsWithRetry(String accessToken, {int maxRetries = 3}) async {
    for (int attempt = 0; attempt < maxRetries; attempt++) {
      try {
        return await _spotifyService.getTopArtistsEnhanced(accessToken, limit: AppConstants.maxTopArtists);
      } catch (e) {
        if (attempt == maxRetries - 1) rethrow;
        
        // Wait before retry with exponential backoff
        await Future.delayed(Duration(seconds: (attempt + 1) * 2));
      }
    }
    return [];
  }

  /// Fetches recent tracks with retry logic and error handling
  Future<List<SpotifyTrack>> _fetchRecentTracksWithRetry(String accessToken, {int maxRetries = 3}) async {
    for (int attempt = 0; attempt < maxRetries; attempt++) {
      try {
        return await _spotifyService.getRecentTracksEnhanced(accessToken, limit: AppConstants.maxRecentTracks);
      } catch (e) {
        if (attempt == maxRetries - 1) rethrow;
        
        // Wait before retry with exponential backoff
        await Future.delayed(Duration(seconds: (attempt + 1) * 2));
      }
    }
    return [];
  }

  /// Checks if data should be refreshed based on local cache timing
  Future<bool> _shouldRefreshBasedOnCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final lastRefreshString = prefs.getString(_lastRefreshKey);
      
      if (lastRefreshString == null) return true;
      
      final lastRefresh = DateTime.parse(lastRefreshString);
      final daysSinceRefresh = DateTime.now().difference(lastRefresh).inDays;
      
      return daysSinceRefresh >= AppConstants.spotifyDataCacheDays;
    } catch (e) {
      developer.log('Error checking cache refresh time: $e', name: 'MusicDataService');
      return true; // Default to refresh if we can't determine
    }
  }

  /// Checks if refresh is allowed (not already in progress)
  Future<bool> _canRefresh() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return !(prefs.getBool(_refreshInProgressKey) ?? false);
    } catch (e) {
      return true;
    }
  }

  /// Sets refresh in progress flag
  Future<void> _setRefreshInProgress(bool inProgress) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_refreshInProgressKey, inProgress);
    } catch (e) {
      developer.log('Error setting refresh progress flag: $e', name: 'MusicDataService');
    }
  }

  /// Updates last refresh time in local cache
  Future<void> _updateLastRefreshTime() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_lastRefreshKey, DateTime.now().toIso8601String());
    } catch (e) {
      developer.log('Error updating last refresh time: $e', name: 'MusicDataService');
    }
  }

  /// Handles token-related errors by clearing stored data
  Future<void> _handleTokenError() async {
    try {
      developer.log('Handling Spotify token error - clearing stored data', name: 'MusicDataService');
      await _spotifyService.clearStoredData();
      
      // Emit null to indicate Spotify disconnection
      _musicProfileController.add(null);
    } catch (e) {
      developer.log('Error handling token error: $e', name: 'MusicDataService');
    }
  }

  /// Handles rate limiting by implementing exponential backoff
  Future<void> _handleRateLimitError() async {
    developer.log('Spotify API rate limit hit - implementing backoff', name: 'MusicDataService');
    
    // Set a longer delay before next refresh attempt
    final prefs = await SharedPreferences.getInstance();
    final backoffTime = DateTime.now().add(const Duration(hours: 1));
    await prefs.setString('spotify_backoff_until', backoffTime.toIso8601String());
  }

  /// Checks if we're currently in a backoff period due to rate limiting
  Future<bool> _isInBackoffPeriod() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final backoffString = prefs.getString('spotify_backoff_until');
      
      if (backoffString == null) return false;
      
      final backoffUntil = DateTime.parse(backoffString);
      return DateTime.now().isBefore(backoffUntil);
    } catch (e) {
      return false;
    }
  }

  /// Forces a refresh of music data for the current user
  Future<MusicProfileModel?> forceRefreshMusicData(String userId) async {
    // Clear any backoff period
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('spotify_backoff_until');
    
    return await getMusicProfile(userId, forceRefresh: true);
  }

  /// Checks if Spotify is currently available (not in backoff period)
  Future<bool> isSpotifyAvailable() async {
    if (await _isInBackoffPeriod()) {
      return false;
    }
    
    try {
      final tokens = await _spotifyService.getStoredTokens();
      return tokens != null;
    } catch (e) {
      return false;
    }
  }

  /// Gets fallback music data when Spotify is unavailable
  Future<MusicProfileModel?> getFallbackMusicData(String userId) async {
    try {
      // Return cached data from Firestore even if expired
      return await _databaseService.getMusicProfile(userId);
    } catch (e) {
      developer.log('Error getting fallback music data: $e', name: 'MusicDataService');
      return null;
    }
  }

  /// Clears all cached music data
  Future<void> clearCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_lastRefreshKey);
      await prefs.remove(_refreshInProgressKey);
      await prefs.remove('spotify_backoff_until');
      
      developer.log('Music data cache cleared', name: 'MusicDataService');
    } catch (e) {
      developer.log('Error clearing cache: $e', name: 'MusicDataService');
    }
  }

  /// Reconnects Spotify and refreshes data
  Future<MusicProfileModel?> reconnectSpotifyAndRefresh(String userId) async {
    try {
      // Clear existing data
      await _spotifyService.clearStoredData();
      await clearCache();
      
      // Perform new OAuth flow
      await _spotifyService.performOAuthFlow();
      
      // Force refresh with new tokens
      return await forceRefreshMusicData(userId);
    } catch (e) {
      developer.log('Error reconnecting Spotify: $e', name: 'MusicDataService');
      rethrow;
    }
  }

  /// Gets the last refresh time for display purposes
  Future<DateTime?> getLastRefreshTime() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final lastRefreshString = prefs.getString(_lastRefreshKey);
      
      if (lastRefreshString != null) {
        return DateTime.parse(lastRefreshString);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  /// Checks if a refresh is currently in progress
  Future<bool> isRefreshInProgress() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool(_refreshInProgressKey) ?? false;
    } catch (e) {
      return false;
    }
  }

  /// Get top artists for a user (for feed provider integration)
  Future<List<SpotifyArtist>> getTopArtists(String userId) async {
    try {
      final profile = await getMusicProfile(userId);
      return profile?.topArtists ?? [];
    } catch (e) {
      developer.log('Error getting top artists for user $userId: $e', name: 'MusicDataService');
      return [];
    }
  }

  /// Disposes of resources
  void dispose() {
    _musicProfileController.close();
  }
}