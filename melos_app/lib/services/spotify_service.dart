import 'dart:convert';
import 'dart:math';
import 'package:crypto/crypto.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
// import 'package:flutter_web_auth_2/flutter_web_auth_2.dart'; // Temporarily disabled
import 'package:http/http.dart' as http;
import '../models/spotify_models.dart';
import '../utils/constants.dart';
import '../utils/error_handler.dart';
import 'crash_reporting_service.dart';

/// Service for handling Spotify OAuth authentication and API calls
class SpotifyService {
  static const String _baseUrl = 'https://api.spotify.com/v1';
  static const String _authUrl = 'https://accounts.spotify.com';
  static const FlutterSecureStorage _secureStorage = FlutterSecureStorage();
  
  // Storage keys for secure token storage
  static const String _accessTokenKey = 'spotify_access_token';
  static const String _refreshTokenKey = 'spotify_refresh_token';
  static const String _tokenExpiryKey = 'spotify_token_expiry';
  static const String _userIdKey = 'spotify_user_id';

  /// Initiates Spotify OAuth 2.0 flow with PKCE
  /// Returns the authorization URL for the user to authenticate
  Future<String> initiateOAuth() async {
    return await ErrorHandler.withRetryAndTimeout(
      () async {
        // Check if we're in demo mode
        if (AppConstants.spotifyClientId == 'demo_spotify_client_id') {
          // Demo mode - simulate successful auth and return demo data
          await _storeDemoTokens();
          return 'demo://spotify-connected';
        }
        
        // Generate PKCE code verifier and challenge
        final codeVerifier = _generateCodeVerifier();
        final codeChallenge = _generateCodeChallenge(codeVerifier);
        
        // Store code verifier securely for later use
        await _secureStorage.write(key: 'spotify_code_verifier', value: codeVerifier);
        
        // Build authorization URL
        final params = {
          'client_id': AppConstants.spotifyClientId,
          'response_type': 'code',
          'redirect_uri': AppConstants.spotifyRedirectUri,
          'code_challenge_method': 'S256',
          'code_challenge': codeChallenge,
          'scope': AppConstants.spotifyScopes.join(' '),
          'show_dialog': 'true',
        };
        
        final uri = Uri.parse('$_authUrl/authorize').replace(queryParameters: params);
        
        CrashReportingService().recordMessage(
          'Spotify OAuth flow initiated',
          level: 'info',
        );
        
        return uri.toString();
      },
      context: 'SpotifyService.initiateOAuth',
      maxRetries: 1, // Don't retry OAuth initiation
    );
  }

  /// Completes OAuth flow by exchanging authorization code for tokens
  Future<SpotifyTokens> exchangeCodeForTokens(String authorizationCode) async {
    return await ErrorHandler.withRetryAndTimeout(
      () async {
        if (authorizationCode.isEmpty) {
          throw AppException(
            type: AppExceptionType.validation,
            message: 'Authorization code cannot be empty',
            context: 'SpotifyService.exchangeCodeForTokens',
          );
        }
        
        final codeVerifier = await _secureStorage.read(key: 'spotify_code_verifier');
        if (codeVerifier == null) {
          throw AppException(
            type: AppExceptionType.authentication,
            message: 'Code verifier not found. Please restart the authentication process.',
            context: 'SpotifyService.exchangeCodeForTokens',
          );
        }

        final response = await http.post(
          Uri.parse('$_authUrl/api/token'),
          headers: {
            'Content-Type': 'application/x-www-form-urlencoded',
          },
          body: {
            'client_id': AppConstants.spotifyClientId,
            'grant_type': 'authorization_code',
            'code': authorizationCode,
            'redirect_uri': AppConstants.spotifyRedirectUri,
            'code_verifier': codeVerifier,
          },
        );

        if (response.statusCode != 200) {
          final error = jsonDecode(response.body);
          throw AppException(
            type: AppExceptionType.authentication,
            message: 'Spotify authentication failed: ${error['error_description'] ?? error['error']}',
            context: 'SpotifyService.exchangeCodeForTokens',
          );
        }

        final tokenData = jsonDecode(response.body);
        final tokens = SpotifyTokens.fromJson(tokenData);
        
        // Store tokens securely
        await _storeTokensSecurely(tokens);
        
        // Clean up code verifier
        await _secureStorage.delete(key: 'spotify_code_verifier');
        
        // Get and store user ID
        final userProfile = await _getUserProfile(tokens.accessToken);
        await _secureStorage.write(key: _userIdKey, value: userProfile['id']);
        
        CrashReportingService().recordMessage(
          'Spotify tokens exchanged successfully',
          level: 'info',
        );
        
        return tokens;
      },
      context: 'SpotifyService.exchangeCodeForTokens',
      maxRetries: 1, // Don't retry token exchange
    );
  }

  /// Refreshes expired access token using refresh token
  Future<SpotifyTokens> refreshTokens(String refreshToken) async {
    return await ErrorHandler.withRetryAndTimeout(
      () async {
        if (refreshToken.isEmpty) {
          throw AppException(
            type: AppExceptionType.validation,
            message: 'Refresh token cannot be empty',
            context: 'SpotifyService.refreshTokens',
          );
        }
        
        final response = await http.post(
          Uri.parse('$_authUrl/api/token'),
          headers: {
            'Content-Type': 'application/x-www-form-urlencoded',
          },
          body: {
            'client_id': AppConstants.spotifyClientId,
            'grant_type': 'refresh_token',
            'refresh_token': refreshToken,
          },
        );

        if (response.statusCode != 200) {
          final error = jsonDecode(response.body);
          throw AppException(
            type: AppExceptionType.authentication,
            message: 'Spotify token refresh failed: ${error['error_description'] ?? error['error']}',
            context: 'SpotifyService.refreshTokens',
          );
        }

        final tokenData = jsonDecode(response.body);
        
        // Create new tokens object, keeping the original refresh token if not provided
        final newTokens = SpotifyTokens(
          accessToken: tokenData['access_token'],
          refreshToken: tokenData['refresh_token'] ?? refreshToken,
          expiresAt: DateTime.now().add(Duration(seconds: tokenData['expires_in'] ?? 3600)),
          tokenType: tokenData['token_type'] ?? 'Bearer',
          scopes: (tokenData['scope'] as String?)?.split(' ') ?? AppConstants.spotifyScopes,
        );
        
        // Store updated tokens securely
        await _storeTokensSecurely(newTokens);
        
        CrashReportingService().recordMessage(
          'Spotify tokens refreshed successfully',
          level: 'info',
        );
        
        return newTokens;
      },
      context: 'SpotifyService.refreshTokens',
      maxRetries: 2,
    );
  }

  /// Fetches user's top artists from Spotify API
  Future<List<SpotifyArtist>> getTopArtists(String accessToken, {int limit = 10}) async {
    final response = await _makeAuthenticatedRequest(
      '$_baseUrl/me/top/artists',
      accessToken,
      queryParams: {
        'limit': limit.toString(),
        'time_range': 'medium_term', // Last 6 months
      },
    );

    final data = jsonDecode(response.body);
    final artists = data['items'] as List;
    
    return artists.map((artist) {
      final images = artist['images'] as List;
      final imageUrl = images.isNotEmpty ? images.first['url'] : '';
      
      return SpotifyArtist(
        artistId: artist['id'],
        artistName: artist['name'],
        artistImageUrl: imageUrl,
      );
    }).toList();
  }

  /// Fetches user's recently played tracks from Spotify API
  Future<List<SpotifyTrack>> getRecentTracks(String accessToken, {int limit = 10}) async {
    final response = await _makeAuthenticatedRequest(
      '$_baseUrl/me/player/recently-played',
      accessToken,
      queryParams: {
        'limit': limit.toString(),
      },
    );

    final data = jsonDecode(response.body);
    final tracks = data['items'] as List;
    
    return tracks.map((item) {
      final track = item['track'];
      final album = track['album'];
      final images = album['images'] as List;
      final albumArt = images.isNotEmpty ? images.first['url'] : '';
      
      return SpotifyTrack(
        trackId: track['id'],
        trackName: track['name'],
        artistName: (track['artists'] as List).first['name'],
        albumArt: albumArt,
        playedAt: DateTime.parse(item['played_at']),
      );
    }).toList();
  }

  /// Gets stored tokens from secure storage
  Future<SpotifyTokens?> getStoredTokens() async {
    final accessToken = await _secureStorage.read(key: _accessTokenKey);
    final refreshToken = await _secureStorage.read(key: _refreshTokenKey);
    final expiryString = await _secureStorage.read(key: _tokenExpiryKey);
    
    if (accessToken == null || refreshToken == null || expiryString == null) {
      return null;
    }
    
    final expiresAt = DateTime.parse(expiryString);
    
    return SpotifyTokens(
      accessToken: accessToken,
      refreshToken: refreshToken,
      expiresAt: expiresAt,
      scopes: AppConstants.spotifyScopes,
    );
  }

  /// Gets stored Spotify user ID
  Future<String?> getStoredUserId() async {
    return await _secureStorage.read(key: _userIdKey);
  }

  /// Checks if stored tokens are expired
  Future<bool> areTokensExpired() async {
    final tokens = await getStoredTokens();
    return tokens?.isExpired ?? true;
  }

  /// Clears all stored Spotify data
  Future<void> clearStoredData() async {
    await _secureStorage.delete(key: _accessTokenKey);
    await _secureStorage.delete(key: _refreshTokenKey);
    await _secureStorage.delete(key: _tokenExpiryKey);
    await _secureStorage.delete(key: _userIdKey);
    await _secureStorage.delete(key: 'spotify_code_verifier');
  }

  /// Performs the complete OAuth flow using flutter_web_auth_2
  /// Temporarily disabled due to flutter_web_auth_2 build issues
  Future<SpotifyTokens> performOAuthFlow() async {
    throw UnimplementedError('OAuth flow temporarily disabled for build compatibility');
    /*
    try {
      final authUrl = await initiateOAuth();
      
      // Launch OAuth flow
      final result = await FlutterWebAuth2.authenticate(
        url: authUrl,
        callbackUrlScheme: AppConstants.spotifyRedirectUri.split('://').first,
      );
      
      // Extract authorization code from callback URL
      final uri = Uri.parse(result);
      final code = uri.queryParameters['code'];
      final error = uri.queryParameters['error'];
      
      if (error != null) {
        throw Exception('OAuth error: $error');
      }
      
      if (code == null) {
        throw Exception('No authorization code received');
      }
      
      // Exchange code for tokens
      return await exchangeCodeForTokens(code);
    } catch (e) {
      await clearStoredData(); // Clean up on error
      rethrow;
    }
    */
  }

  /// Gets valid access token, refreshing if necessary
  Future<String> getValidAccessToken() async {
    final tokens = await getStoredTokens();
    
    if (tokens == null) {
      throw Exception('No Spotify tokens found. Please authenticate first.');
    }
    
    if (tokens.isExpired) {
      final refreshedTokens = await refreshTokens(tokens.refreshToken);
      return refreshedTokens.accessToken;
    }
    
    return tokens.accessToken;
  }

  // Private helper methods

  /// Generates a cryptographically secure code verifier for PKCE
  String _generateCodeVerifier() {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-._~';
    final random = Random.secure();
    return List.generate(128, (i) => chars[random.nextInt(chars.length)]).join();
  }

  /// Generates code challenge from code verifier using SHA256
  String _generateCodeChallenge(String codeVerifier) {
    final bytes = utf8.encode(codeVerifier);
    final digest = sha256.convert(bytes);
    return base64Url.encode(digest.bytes).replaceAll('=', '');
  }

  /// Stores tokens securely with encryption
  Future<void> _storeTokensSecurely(SpotifyTokens tokens) async {
    await _secureStorage.write(key: _accessTokenKey, value: tokens.accessToken);
    await _secureStorage.write(key: _refreshTokenKey, value: tokens.refreshToken);
    await _secureStorage.write(key: _tokenExpiryKey, value: tokens.expiresAt.toIso8601String());
  }

  /// Makes authenticated HTTP request with automatic token refresh
  Future<http.Response> _makeAuthenticatedRequest(
    String url,
    String accessToken, {
    Map<String, String>? queryParams,
    Map<String, String>? headers,
  }) async {
    final uri = Uri.parse(url).replace(queryParameters: queryParams);
    
    final response = await http.get(
      uri,
      headers: {
        'Authorization': 'Bearer $accessToken',
        'Content-Type': 'application/json',
        ...?headers,
      },
    );

    if (response.statusCode == 401) {
      // Token might be expired, try to refresh
      final tokens = await getStoredTokens();
      if (tokens != null) {
        final refreshedTokens = await refreshTokens(tokens.refreshToken);
        
        // Retry request with new token
        final retryResponse = await http.get(
          uri,
          headers: {
            'Authorization': 'Bearer ${refreshedTokens.accessToken}',
            'Content-Type': 'application/json',
            ...?headers,
          },
        );
        
        if (retryResponse.statusCode != 200) {
          throw Exception('Spotify API error: ${retryResponse.statusCode} - ${retryResponse.body}');
        }
        
        return retryResponse;
      }
    }

    if (response.statusCode != 200) {
      throw Exception('Spotify API error: ${response.statusCode} - ${response.body}');
    }

    return response;
  }

  /// Gets user profile information
  Future<Map<String, dynamic>> _getUserProfile(String accessToken) async {
    final response = await _makeAuthenticatedRequest('$_baseUrl/me', accessToken);
    return jsonDecode(response.body);
  }

  /// Demo mode methods for testing without real Spotify credentials
  
  /// Store demo tokens for testing
  Future<void> _storeDemoTokens() async {
    await _secureStorage.write(key: _accessTokenKey, value: 'demo_access_token');
    await _secureStorage.write(key: _refreshTokenKey, value: 'demo_refresh_token');
    await _secureStorage.write(key: _userIdKey, value: 'demo_user_id');
    
    final expiryTime = DateTime.now().add(const Duration(hours: 1));
    await _secureStorage.write(key: _tokenExpiryKey, value: expiryTime.toIso8601String());
  }

  /// Get demo top artists for testing
  Future<List<SpotifyArtist>> getDemoTopArtists() async {
    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 500));
    
    return [
      SpotifyArtist(
        artistId: 'demo_artist_1',
        artistName: 'Tame Impala',
        artistImageUrl: 'https://images.unsplash.com/photo-1493225457124-a3eb161ffa5f?w=150&h=150&fit=crop',
      ),
      SpotifyArtist(
        artistId: 'demo_artist_2',
        artistName: 'Flume',
        artistImageUrl: 'https://images.unsplash.com/photo-1571019613454-1cb2f99b2d8b?w=150&h=150&fit=crop',
      ),
      SpotifyArtist(
        artistId: 'demo_artist_3',
        artistName: 'A.R. Rahman',
        artistImageUrl: 'https://images.unsplash.com/photo-1493225457124-a3eb161ffa5f?w=150&h=150&fit=crop',
      ),
      SpotifyArtist(
        artistId: 'demo_artist_4',
        artistName: 'Kendrick Lamar',
        artistImageUrl: 'https://images.unsplash.com/photo-1571019613454-1cb2f99b2d8b?w=150&h=150&fit=crop',
      ),
    ];
  }

  /// Get demo recent tracks for testing
  Future<List<SpotifyTrack>> getDemoRecentTracks() async {
    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 500));
    
    return [
      SpotifyTrack(
        trackId: 'demo_track_1',
        trackName: 'The Less I Know The Better',
        artistName: 'Tame Impala',
        albumArt: 'https://images.unsplash.com/photo-1493225457124-a3eb161ffa5f?w=150&h=150&fit=crop',
        playedAt: DateTime.now().subtract(const Duration(hours: 1)),
      ),
      SpotifyTrack(
        trackId: 'demo_track_2',
        trackName: 'Never Be Like You',
        artistName: 'Flume',
        albumArt: 'https://images.unsplash.com/photo-1571019613454-1cb2f99b2d8b?w=150&h=150&fit=crop',
        playedAt: DateTime.now().subtract(const Duration(hours: 2)),
      ),
      SpotifyTrack(
        trackId: 'demo_track_3',
        trackName: 'Jai Ho',
        artistName: 'A.R. Rahman',
        albumArt: 'https://images.unsplash.com/photo-1493225457124-a3eb161ffa5f?w=150&h=150&fit=crop',
        playedAt: DateTime.now().subtract(const Duration(hours: 3)),
      ),
    ];
  }

  /// Check if we're in demo mode
  bool get isDemoMode => AppConstants.spotifyClientId == 'demo_spotify_client_id';

  /// Enhanced methods that use demo data when in demo mode
  Future<List<SpotifyArtist>> getTopArtistsEnhanced(String? accessToken, {int limit = 10}) async {
    if (isDemoMode || accessToken == null || accessToken == 'demo_access_token') {
      return getDemoTopArtists();
    }
    return getTopArtists(accessToken, limit: limit);
  }

  Future<List<SpotifyTrack>> getRecentTracksEnhanced(String? accessToken, {int limit = 10}) async {
    if (isDemoMode || accessToken == null || accessToken == 'demo_access_token') {
      return getDemoRecentTracks();
    }
    return getRecentTracks(accessToken, limit: limit);
  }
}