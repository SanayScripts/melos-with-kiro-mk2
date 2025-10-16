import 'dart:async';
import 'dart:developer' as developer;
import 'package:flutter/foundation.dart';
import '../models/music_profile_model.dart';
import '../services/music_data_service.dart';
import '../services/spotify_service.dart';

/// Provider for managing music data state and Spotify integration
class MusicProvider with ChangeNotifier {
  final MusicDataService _musicDataService = MusicDataService();
  final SpotifyService _spotifyService = SpotifyService();
  
  MusicProfileModel? _musicProfile;
  bool _isLoading = false;
  bool _isRefreshing = false;
  String? _error;
  bool _isSpotifyConnected = false;
  DateTime? _lastRefreshTime;
  StreamSubscription<MusicProfileModel?>? _musicProfileSubscription;

  // Getters
  MusicProfileModel? get musicProfile => _musicProfile;
  bool get isLoading => _isLoading;
  bool get isRefreshing => _isRefreshing;
  String? get error => _error;
  bool get isSpotifyConnected => _isSpotifyConnected;
  DateTime? get lastRefreshTime => _lastRefreshTime;
  bool get hasValidMusicData => _musicProfile != null && !_musicProfile!.needsRefresh();

  /// Initializes the provider and sets up listeners
  Future<void> initialize(String userId) async {
    try {
      _setLoading(true);
      _clearError();
      
      // Check Spotify connection status
      await _checkSpotifyConnection();
      
      // Get last refresh time
      _lastRefreshTime = await _musicDataService.getLastRefreshTime();
      
      // Subscribe to music profile updates
      _musicProfileSubscription = _musicDataService.musicProfileStream.listen(
        (profile) {
          _musicProfile = profile;
          notifyListeners();
        },
        onError: (error) {
          _setError('Failed to load music data: $error');
        },
      );
      
      // Load initial music profile
      await loadMusicProfile(userId);
      
    } catch (e) {
      _setError('Failed to initialize music provider: $e');
      developer.log('Error initializing MusicProvider: $e', name: 'MusicProvider');
    } finally {
      _setLoading(false);
    }
  }

  /// Loads music profile for the specified user
  Future<void> loadMusicProfile(String userId) async {
    try {
      _clearError();
      
      if (!_isLoading) {
        _setLoading(true);
      }
      
      final profile = await _musicDataService.getMusicProfile(userId);
      _musicProfile = profile;
      
      // Update last refresh time
      _lastRefreshTime = await _musicDataService.getLastRefreshTime();
      
      notifyListeners();
      
    } catch (e) {
      _setError('Failed to load music profile: $e');
      developer.log('Error loading music profile: $e', name: 'MusicProvider');
    } finally {
      if (_isLoading) {
        _setLoading(false);
      }
    }
  }

  /// Forces a refresh of music data from Spotify
  Future<void> refreshMusicData(String userId) async {
    if (_isRefreshing) return;
    
    try {
      _setRefreshing(true);
      _clearError();
      
      if (!_isSpotifyConnected) {
        throw Exception('Spotify is not connected. Please reconnect your account.');
      }
      
      final profile = await _musicDataService.forceRefreshMusicData(userId);
      _musicProfile = profile;
      
      // Update last refresh time
      _lastRefreshTime = await _musicDataService.getLastRefreshTime();
      
      notifyListeners();
      
    } catch (e) {
      _setError('Failed to refresh music data: $e');
      developer.log('Error refreshing music data: $e', name: 'MusicProvider');
    } finally {
      _setRefreshing(false);
    }
  }

  /// Connects or reconnects Spotify account
  Future<void> connectSpotify(String userId) async {
    try {
      _setLoading(true);
      _clearError();
      
      // Perform OAuth flow
      await _spotifyService.performOAuthFlow();
      
      // Update connection status
      _isSpotifyConnected = true;
      
      // Refresh music data with new connection
      await refreshMusicData(userId);
      
    } catch (e) {
      _setError('Failed to connect Spotify: $e');
      developer.log('Error connecting Spotify: $e', name: 'MusicProvider');
    } finally {
      _setLoading(false);
    }
  }

  /// Reconnects Spotify account and refreshes data
  Future<void> reconnectSpotify(String userId) async {
    try {
      _setLoading(true);
      _clearError();
      
      final profile = await _musicDataService.reconnectSpotifyAndRefresh(userId);
      _musicProfile = profile;
      _isSpotifyConnected = true;
      
      // Update last refresh time
      _lastRefreshTime = await _musicDataService.getLastRefreshTime();
      
      notifyListeners();
      
    } catch (e) {
      _setError('Failed to reconnect Spotify: $e');
      developer.log('Error reconnecting Spotify: $e', name: 'MusicProvider');
    } finally {
      _setLoading(false);
    }
  }

  /// Disconnects Spotify account
  Future<void> disconnectSpotify() async {
    try {
      _clearError();
      
      await _spotifyService.clearStoredData();
      await _musicDataService.clearCache();
      
      _isSpotifyConnected = false;
      _musicProfile = null;
      _lastRefreshTime = null;
      
      notifyListeners();
      
    } catch (e) {
      _setError('Failed to disconnect Spotify: $e');
      developer.log('Error disconnecting Spotify: $e', name: 'MusicProvider');
    }
  }

  /// Checks if Spotify is currently available
  Future<bool> checkSpotifyAvailability() async {
    try {
      return await _musicDataService.isSpotifyAvailable();
    } catch (e) {
      developer.log('Error checking Spotify availability: $e', name: 'MusicProvider');
      return false;
    }
  }

  /// Gets fallback music data when Spotify is unavailable
  Future<void> loadFallbackData(String userId) async {
    try {
      _clearError();
      
      final profile = await _musicDataService.getFallbackMusicData(userId);
      _musicProfile = profile;
      
      if (profile == null) {
        _setError('No cached music data available. Please connect Spotify.');
      }
      
      notifyListeners();
      
    } catch (e) {
      _setError('Failed to load fallback data: $e');
      developer.log('Error loading fallback data: $e', name: 'MusicProvider');
    }
  }

  /// Checks if music data needs refresh
  bool needsRefresh() {
    return _musicProfile?.needsRefresh() ?? true;
  }

  /// Gets time until next refresh is needed
  Duration? getTimeUntilRefresh() {
    if (_musicProfile == null) return null;
    
    final nextRefreshTime = _musicProfile!.lastUpdated.add(const Duration(days: 7));
    final now = DateTime.now();
    
    if (now.isAfter(nextRefreshTime)) {
      return Duration.zero;
    }
    
    return nextRefreshTime.difference(now);
  }

  /// Checks Spotify connection status
  Future<void> _checkSpotifyConnection() async {
    try {
      final tokens = await _spotifyService.getStoredTokens();
      _isSpotifyConnected = tokens != null && !tokens.isExpired;
    } catch (e) {
      _isSpotifyConnected = false;
      developer.log('Error checking Spotify connection: $e', name: 'MusicProvider');
    }
  }

  /// Sets loading state
  void _setLoading(bool loading) {
    if (_isLoading != loading) {
      _isLoading = loading;
      notifyListeners();
    }
  }

  /// Sets refreshing state
  void _setRefreshing(bool refreshing) {
    if (_isRefreshing != refreshing) {
      _isRefreshing = refreshing;
      notifyListeners();
    }
  }

  /// Sets error message
  void _setError(String error) {
    _error = error;
    notifyListeners();
  }

  /// Clears error message
  void _clearError() {
    if (_error != null) {
      _error = null;
      notifyListeners();
    }
  }

  /// Clears all data and resets state
  void clear() {
    _musicProfile = null;
    _isLoading = false;
    _isRefreshing = false;
    _error = null;
    _isSpotifyConnected = false;
    _lastRefreshTime = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _musicProfileSubscription?.cancel();
    _musicDataService.dispose();
    super.dispose();
  }
}