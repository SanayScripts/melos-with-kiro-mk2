import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import '../models/community_model.dart';
import '../models/music_profile_model.dart';

class DataCacheService {
  static const String _userCacheKey = 'cached_users';
  static const String _communityCacheKey = 'cached_communities';
  static const String _musicProfileCacheKey = 'cached_music_profiles';
  static const String _currentUserKey = 'cached_current_user';
  static const String _lastUpdateKey = 'last_cache_update';
  static const Duration _cacheExpiration = Duration(hours: 24);

  static SharedPreferences? _prefs;

  /// Initialize the cache service
  static Future<void> initialize() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  /// Check if cache is expired
  static bool isCacheExpired() {
    final lastUpdate = _prefs?.getInt(_lastUpdateKey);
    if (lastUpdate == null) return true;
    
    final lastUpdateTime = DateTime.fromMillisecondsSinceEpoch(lastUpdate);
    return DateTime.now().difference(lastUpdateTime) > _cacheExpiration;
  }

  /// Update cache timestamp
  static Future<void> updateCacheTimestamp() async {
    await _prefs?.setInt(_lastUpdateKey, DateTime.now().millisecondsSinceEpoch);
  }

  // User caching methods
  
  /// Cache a list of users
  static Future<void> cacheUsers(List<UserModel> users) async {
    final usersJson = users.map((user) => user.toJson()).toList();
    await _prefs?.setString(_userCacheKey, jsonEncode(usersJson));
    await updateCacheTimestamp();
  }

  /// Get cached users
  static List<UserModel>? getCachedUsers() {
    if (isCacheExpired()) return null;
    
    final usersString = _prefs?.getString(_userCacheKey);
    if (usersString == null) return null;

    try {
      final List<dynamic> usersJson = jsonDecode(usersString);
      return usersJson.map((json) => UserModel.fromJson(json)).toList();
    } catch (e) {
      return null;
    }
  }

  /// Cache current user
  static Future<void> cacheCurrentUser(UserModel user) async {
    await _prefs?.setString(_currentUserKey, jsonEncode(user.toJson()));
  }

  /// Get cached current user
  static UserModel? getCachedCurrentUser() {
    final userString = _prefs?.getString(_currentUserKey);
    if (userString == null) return null;

    try {
      final userJson = jsonDecode(userString);
      return UserModel.fromJson(userJson);
    } catch (e) {
      return null;
    }
  }

  // Community caching methods
  
  /// Cache a list of communities
  static Future<void> cacheCommunities(List<CommunityModel> communities) async {
    final communitiesJson = communities.map((community) => community.toJson()).toList();
    await _prefs?.setString(_communityCacheKey, jsonEncode(communitiesJson));
    await updateCacheTimestamp();
  }

  /// Get cached communities
  static List<CommunityModel>? getCachedCommunities() {
    if (isCacheExpired()) return null;
    
    final communitiesString = _prefs?.getString(_communityCacheKey);
    if (communitiesString == null) return null;

    try {
      final List<dynamic> communitiesJson = jsonDecode(communitiesString);
      return communitiesJson.map((json) => CommunityModel.fromJson(json)).toList();
    } catch (e) {
      return null;
    }
  }

  // Music profile caching methods
  
  /// Cache music profiles (map of userId to MusicProfileModel)
  static Future<void> cacheMusicProfiles(Map<String, MusicProfileModel> profiles) async {
    final profilesJson = <String, dynamic>{};
    profiles.forEach((userId, profile) {
      profilesJson[userId] = profile.toJson();
    });
    await _prefs?.setString(_musicProfileCacheKey, jsonEncode(profilesJson));
    await updateCacheTimestamp();
  }

  /// Get cached music profiles
  static Map<String, MusicProfileModel>? getCachedMusicProfiles() {
    if (isCacheExpired()) return null;
    
    final profilesString = _prefs?.getString(_musicProfileCacheKey);
    if (profilesString == null) return null;

    try {
      final Map<String, dynamic> profilesJson = jsonDecode(profilesString);
      final profiles = <String, MusicProfileModel>{};
      profilesJson.forEach((userId, json) {
        profiles[userId] = MusicProfileModel.fromJson(json);
      });
      return profiles;
    } catch (e) {
      return null;
    }
  }

  /// Cache a single music profile
  static Future<void> cacheMusicProfile(String userId, MusicProfileModel profile) async {
    final existingProfiles = getCachedMusicProfiles() ?? <String, MusicProfileModel>{};
    existingProfiles[userId] = profile;
    await cacheMusicProfiles(existingProfiles);
  }

  /// Get a single cached music profile
  static MusicProfileModel? getCachedMusicProfile(String userId) {
    final profiles = getCachedMusicProfiles();
    return profiles?[userId];
  }

  // Cache management methods
  
  /// Clear all cached data
  static Future<void> clearAllCache() async {
    await _prefs?.remove(_userCacheKey);
    await _prefs?.remove(_communityCacheKey);
    await _prefs?.remove(_musicProfileCacheKey);
    await _prefs?.remove(_currentUserKey);
    await _prefs?.remove(_lastUpdateKey);
  }

  /// Clear expired cache
  static Future<void> clearExpiredCache() async {
    if (isCacheExpired()) {
      await clearAllCache();
    }
  }

  /// Get cache size information
  static Map<String, bool> getCacheStatus() {
    return {
      'hasUsers': _prefs?.getString(_userCacheKey) != null,
      'hasCommunities': _prefs?.getString(_communityCacheKey) != null,
      'hasMusicProfiles': _prefs?.getString(_musicProfileCacheKey) != null,
      'hasCurrentUser': _prefs?.getString(_currentUserKey) != null,
      'isExpired': isCacheExpired(),
    };
  }

  // Specific cache methods for different data types
  
  /// Cache user preferences (genres, settings, etc.)
  static Future<void> cacheUserPreferences(Map<String, dynamic> preferences) async {
    await _prefs?.setString('user_preferences', jsonEncode(preferences));
  }

  /// Get cached user preferences
  static Map<String, dynamic>? getCachedUserPreferences() {
    final prefsString = _prefs?.getString('user_preferences');
    if (prefsString == null) return null;

    try {
      return jsonDecode(prefsString);
    } catch (e) {
      return null;
    }
  }

  /// Cache search history
  static Future<void> cacheSearchHistory(List<String> searchTerms) async {
    await _prefs?.setStringList('search_history', searchTerms);
  }

  /// Get cached search history
  static List<String>? getCachedSearchHistory() {
    return _prefs?.getStringList('search_history');
  }

  /// Add to search history
  static Future<void> addToSearchHistory(String searchTerm) async {
    final history = getCachedSearchHistory() ?? <String>[];
    
    // Remove if already exists to avoid duplicates
    history.remove(searchTerm);
    
    // Add to beginning
    history.insert(0, searchTerm);
    
    // Keep only last 10 searches
    if (history.length > 10) {
      history.removeRange(10, history.length);
    }
    
    await cacheSearchHistory(history);
  }

  /// Cache app settings
  static Future<void> cacheAppSettings(Map<String, dynamic> settings) async {
    await _prefs?.setString('app_settings', jsonEncode(settings));
  }

  /// Get cached app settings
  static Map<String, dynamic>? getCachedAppSettings() {
    final settingsString = _prefs?.getString('app_settings');
    if (settingsString == null) return null;

    try {
      return jsonDecode(settingsString);
    } catch (e) {
      return null;
    }
  }
}