import 'dart:math';

class AppUtils {
  // Distance calculation using Haversine formula
  static double calculateDistance(
    double lat1, 
    double lng1, 
    double lat2, 
    double lng2
  ) {
    const double earthRadius = 6371; // Earth's radius in kilometers
    
    // Convert degrees to radians
    double lat1Rad = lat1 * (pi / 180);
    double lng1Rad = lng1 * (pi / 180);
    double lat2Rad = lat2 * (pi / 180);
    double lng2Rad = lng2 * (pi / 180);
    
    // Calculate differences
    double deltaLat = lat2Rad - lat1Rad;
    double deltaLng = lng2Rad - lng1Rad;
    
    // Haversine formula
    double a = sin(deltaLat / 2) * sin(deltaLat / 2) +
        cos(lat1Rad) * cos(lat2Rad) *
        sin(deltaLng / 2) * sin(deltaLng / 2);
    
    double c = 2 * atan2(sqrt(a), sqrt(1 - a));
    
    return earthRadius * c;
  }

  // Calculate match percentage based on shared genres
  static int calculateMatchPercentage(
    List<String> userGenres, 
    List<String> otherUserGenres
  ) {
    if (userGenres.isEmpty || otherUserGenres.isEmpty) {
      return 0;
    }
    
    // Find shared genres
    final sharedGenres = userGenres
        .where((genre) => otherUserGenres.contains(genre))
        .toSet()
        .length;
    
    // Calculate percentage: (shared genres / 3) × 100
    // Since users must have exactly 3 genres
    return ((sharedGenres / 3) * 100).round();
  }

  // Check if two users are within specified radius
  static bool areUsersNearby(
    double lat1, 
    double lng1, 
    double lat2, 
    double lng2, 
    double radiusKm
  ) {
    return calculateDistance(lat1, lng1, lat2, lng2) <= radiusKm;
  }

  // Filter users within city and radius
  static bool isUserInRange(
    String userCity,
    double userLat,
    double userLng,
    String otherUserCity,
    double otherUserLat,
    double otherUserLng,
    {double radiusKm = 50.0}
  ) {
    // First check if same city
    if (userCity.toLowerCase() == otherUserCity.toLowerCase()) {
      return true;
    }
    
    // Then check distance
    return areUsersNearby(userLat, userLng, otherUserLat, otherUserLng, radiusKm);
  }

  // ========== SPOTIFY UTILITIES ==========

  /// Determines if a Spotify API error is retryable
  static bool isRetryableSpotifyError(dynamic error) {
    final errorString = error.toString().toLowerCase();
    
    // Network errors are retryable
    if (errorString.contains('network') || 
        errorString.contains('connection') ||
        errorString.contains('timeout')) {
      return true;
    }
    
    // 5xx server errors are retryable
    if (errorString.contains('500') || 
        errorString.contains('502') || 
        errorString.contains('503') || 
        errorString.contains('504')) {
      return true;
    }
    
    // Rate limiting (429) is retryable with backoff
    if (errorString.contains('429')) {
      return true;
    }
    
    return false;
  }

  /// Gets appropriate retry delay based on error type
  static Duration getRetryDelay(dynamic error, int attemptNumber) {
    final errorString = error.toString().toLowerCase();
    
    // Rate limiting - use exponential backoff starting at 1 minute
    if (errorString.contains('429')) {
      return Duration(minutes: pow(2, attemptNumber).toInt());
    }
    
    // Network errors - shorter exponential backoff
    if (errorString.contains('network') || 
        errorString.contains('connection') ||
        errorString.contains('timeout')) {
      return Duration(seconds: pow(2, attemptNumber).toInt() * 5);
    }
    
    // Server errors - medium backoff
    return Duration(seconds: pow(2, attemptNumber).toInt() * 10);
  }

  /// Checks if error indicates token issues
  static bool isTokenError(dynamic error) {
    final errorString = error.toString().toLowerCase();
    
    return errorString.contains('401') || 
           errorString.contains('unauthorized') ||
           errorString.contains('token') ||
           errorString.contains('expired') ||
           errorString.contains('invalid_token');
  }

  /// Gets user-friendly error message for Spotify errors
  static String getSpotifyErrorMessage(dynamic error) {
    final errorString = error.toString().toLowerCase();
    
    if (isTokenError(error)) {
      return 'Your Spotify connection has expired. Please reconnect your account.';
    }
    
    if (errorString.contains('429')) {
      return 'Spotify API rate limit reached. Please try again later.';
    }
    
    if (errorString.contains('network') || 
        errorString.contains('connection')) {
      return 'Network error. Please check your internet connection.';
    }
    
    if (errorString.contains('500') || 
        errorString.contains('502') || 
        errorString.contains('503') || 
        errorString.contains('504')) {
      return 'Spotify servers are temporarily unavailable. Please try again later.';
    }
    
    if (errorString.contains('403')) {
      return 'Access denied. Please check your Spotify account permissions.';
    }
    
    if (errorString.contains('404')) {
      return 'Spotify data not found. This might be normal for new accounts.';
    }
    
    return 'Unable to connect to Spotify. Please try again later.';
  }

  /// Calculates next allowed request time based on rate limiting
  static DateTime calculateBackoffTime(int attemptNumber) {
    final backoffMinutes = pow(2, attemptNumber).toInt();
    return DateTime.now().add(Duration(minutes: backoffMinutes));
  }
}