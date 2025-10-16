import 'package:flutter/material.dart';

/// App-wide constants including colors, text styles, and configuration values
class AppConstants {
  // Private constructor to prevent instantiation
  AppConstants._();

  // ==================== COLORS ====================
  
  /// Primary purple color used throughout the app
  static const Color primaryPurple = Color(0xFF6B46C1);
  
  /// Light purple for accents and highlights
  static const Color lightPurple = Color(0xFF9F7AEA);
  
  /// Dark purple for text and emphasis
  static const Color darkPurple = Color(0xFF553C9A);
  
  /// Background colors
  static const Color backgroundColor = Color(0xFFF8FAFC);
  static const Color cardBackground = Colors.white;
  static const Color surfaceColor = Color(0xFFF1F5F9);
  
  /// Text colors
  static const Color primaryTextColor = Color(0xFF1E293B);
  static const Color secondaryTextColor = Color(0xFF64748B);
  static const Color lightTextColor = Color(0xFF94A3B8);
  
  /// Message bubble colors
  static const Color sentMessageColor = primaryPurple;
  static const Color receivedMessageColor = Color(0xFFE2E8F0);
  
  /// Status colors
  static const Color successColor = Color(0xFF10B981);
  static const Color errorColor = Color(0xFFEF4444);
  static const Color warningColor = Color(0xFFF59E0B);
  
  /// Border and divider colors
  static const Color borderColor = Color(0xFFE2E8F0);
  static const Color dividerColor = Color(0xFFCBD5E1);
  
  /// Card color (alias for cardBackground)
  static const Color cardColor = cardBackground;

  // ==================== TEXT STYLES ====================
  
  /// Heading text styles
  static const TextStyle headingLarge = TextStyle(
    fontSize: 32,
    fontWeight: FontWeight.bold,
    color: primaryTextColor,
    height: 1.2,
  );
  
  static const TextStyle headingMedium = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.bold,
    color: primaryTextColor,
    height: 1.3,
  );
  
  static const TextStyle headingSmall = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    color: primaryTextColor,
    height: 1.4,
  );
  
  /// Body text styles
  static const TextStyle bodyLarge = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.normal,
    color: primaryTextColor,
    height: 1.5,
  );
  
  static const TextStyle bodyMedium = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.normal,
    color: primaryTextColor,
    height: 1.5,
  );
  
  static const TextStyle bodySmall = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.normal,
    color: secondaryTextColor,
    height: 1.4,
  );
  
  /// Caption and label styles
  static const TextStyle caption = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.normal,
    color: lightTextColor,
    height: 1.3,
  );
  
  static const TextStyle label = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: primaryTextColor,
    height: 1.2,
  );
  
  /// Button text styles
  static const TextStyle buttonText = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: Colors.white,
    height: 1.2,
  );
  
  static const TextStyle buttonTextSecondary = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: primaryPurple,
    height: 1.2,
  );

  // ==================== DIMENSIONS ====================
  
  /// Padding and margin values
  static const double paddingXS = 4.0;
  static const double paddingS = 8.0;
  static const double paddingM = 16.0;
  static const double paddingL = 24.0;
  static const double paddingXL = 32.0;
  
  /// Border radius values
  static const double radiusS = 8.0;
  static const double radiusM = 12.0;
  static const double radiusL = 16.0;
  static const double radiusXL = 24.0;
  
  /// Icon sizes
  static const double iconS = 16.0;
  static const double iconM = 24.0;
  static const double iconL = 32.0;
  static const double iconXL = 48.0;
  
  /// Profile image sizes
  static const double profileImageS = 40.0;
  static const double profileImageM = 60.0;
  static const double profileImageL = 80.0;
  static const double profileImageXL = 120.0;
  
  /// Card dimensions
  static const double cardElevation = 2.0;
  static const double cardMaxWidth = 400.0;

  // ==================== CONFIGURATION VALUES ====================
  
  /// API and service configuration
  static const String spotifyClientId = 'demo_spotify_client_id'; // Demo mode - replace with real client ID
  static const String spotifyRedirectUri = 'com.example.melosapp://callback';
  static const List<String> spotifyScopes = [
    'user-read-private',
    'user-read-email',
    'user-top-read',
    'user-read-recently-played',
  ];
  
  /// Google Maps configuration
  static const String googleMapsApiKey = 'your_google_maps_api_key_here';
  
  /// Location and distance settings
  static const double defaultLocationRadius = 50.0; // 50km radius
  static const double mapMarkerSize = 40.0;
  
  /// Data limits and validation
  static const int maxGenreSelection = 3;
  static const int maxCommunityGenres = 2;
  static const int maxBioLength = 500;
  static const int maxPostLength = 300;
  static const int maxMessageLength = 500;
  static const int maxCommunityNameLength = 50;
  static const int maxCommunityDescriptionLength = 200;
  
  /// Feed and pagination settings
  static const int feedPageSize = 20;
  static const int maxTopArtists = 10;
  static const int maxRecentTracks = 10;
  
  /// Cache and refresh settings
  static const int spotifyDataCacheDays = 7;
  static const int imageCacheDays = 7;
  static const int userDataCacheHours = 24;
  
  /// Image settings
  static const int maxImageWidth = 800;
  static const int maxImageHeight = 800;
  static const int imageQuality = 85;

  // ==================== MUSIC GENRES ====================
  
  /// Available music genres for user selection
  static const List<String> musicGenres = [
    'Pop',
    'Rock',
    'Hip Hop',
    'R&B',
    'Country',
    'Electronic',
    'Jazz',
    'Classical',
    'Folk',
    'Reggae',
    'Blues',
    'Punk',
    'Metal',
    'Alternative',
    'Indie',
    'Funk',
    'Soul',
    'Gospel',
    'Latin',
    'World Music',
    'Ambient',
    'House',
    'Techno',
    'Dubstep',
    'Trap',
  ];

  // ==================== ERROR MESSAGES ====================
  
  /// Authentication error messages
  static const String authErrorInvalidEmail = 'Please enter a valid email address';
  static const String authErrorWeakPassword = 'Password must be at least 6 characters';
  static const String authErrorUserNotFound = 'No account found with this email';
  static const String authErrorWrongPassword = 'Incorrect password';
  static const String authErrorEmailInUse = 'An account already exists with this email';
  static const String authErrorNetworkError = 'Network error. Please check your connection';
  
  /// General error messages
  static const String errorGeneral = 'Something went wrong. Please try again';
  static const String errorNoInternet = 'No internet connection';
  static const String errorLocationPermission = 'Location permission is required';
  static const String errorCameraPermission = 'Camera permission is required';
  static const String errorPhotoPermission = 'Photo library permission is required';
  
  /// Validation error messages
  static const String errorRequiredField = 'This field is required';
  static const String errorInvalidInput = 'Please enter valid information';
  static const String errorGenreSelection = 'Please select exactly 3 genres';
  static const String errorCommunityGenreSelection = 'Please select exactly 2 genres';

  // ==================== SUCCESS MESSAGES ====================
  
  static const String successProfileUpdated = 'Profile updated successfully';
  static const String successCommunityCreated = 'Community created successfully';
  static const String successCommunityJoined = 'Joined community successfully';
  static const String successMessageSent = 'Message sent';
  static const String successSpotifyConnected = 'Spotify connected successfully';

  // ==================== EMPTY STATE MESSAGES ====================
  
  static const String emptyFeedTitle = 'No matches found';
  static const String emptyFeedMessage = 'Try adjusting your location or check back later for new users';
  static const String emptyCommunitiesTitle = 'No communities yet';
  static const String emptyCommunitiesMessage = 'Be the first to create a music community in your area';
  static const String emptyMessagesTitle = 'No conversations yet';
  static const String emptyMessagesMessage = 'Start connecting with other music lovers to begin chatting';
  static const String emptyMapTitle = 'No users nearby';
  static const String emptyMapMessage = 'No music lovers found in your area. Check back later!';
}