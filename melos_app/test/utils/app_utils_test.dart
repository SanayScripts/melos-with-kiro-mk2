import 'package:flutter_test/flutter_test.dart';
import 'package:melos_app/utils/app_utils.dart';
import 'dart:math';

void main() {
  group('AppUtils Tests', () {
    group('Distance Calculation', () {
      test('should calculate distance between two points correctly', () {
        // Arrange - New York to Los Angeles (approximately 3944 km)
        const lat1 = 40.7128; // New York
        const lng1 = -74.0060;
        const lat2 = 34.0522; // Los Angeles
        const lng2 = -118.2437;
        const expectedDistance = 3944.0; // Approximate distance in km

        // Act
        final distance = AppUtils.calculateDistance(lat1, lng1, lat2, lng2);

        // Assert - Allow 50km tolerance for approximation
        expect(distance, closeTo(expectedDistance, 50.0));
      });

      test('should return zero distance for same coordinates', () {
        // Arrange
        const lat = 40.7128;
        const lng = -74.0060;

        // Act
        final distance = AppUtils.calculateDistance(lat, lng, lat, lng);

        // Assert
        expect(distance, closeTo(0.0, 0.1));
      });

      test('should calculate short distances accurately', () {
        // Arrange - Two points in Manhattan (approximately 1.6 km apart)
        const lat1 = 40.7589; // Times Square
        const lng1 = -73.9851;
        const lat2 = 40.7505; // Empire State Building
        const lng2 = -73.9934;
        const expectedDistance = 1.6; // Approximate distance in km

        // Act
        final distance = AppUtils.calculateDistance(lat1, lng1, lat2, lng2);

        // Assert - Allow 0.5km tolerance for short distances
        expect(distance, closeTo(expectedDistance, 0.5));
      });

      test('should handle negative coordinates correctly', () {
        // Arrange - Sydney to Buenos Aires
        const lat1 = -33.8688; // Sydney
        const lng1 = 151.2093;
        const lat2 = -34.6037; // Buenos Aires
        const lng2 = -58.3816;

        // Act
        final distance = AppUtils.calculateDistance(lat1, lng1, lat2, lng2);

        // Assert - Should return a positive distance
        expect(distance, greaterThan(0));
        expect(distance, closeTo(11000, 1000)); // Approximately 11,000 km
      });
    });

    group('Match Percentage Calculation', () {
      test('should calculate 100% match for identical genres', () {
        // Arrange
        final userGenres = ['Rock', 'Pop', 'Jazz'];
        final otherUserGenres = ['Rock', 'Pop', 'Jazz'];

        // Act
        final matchPercentage = AppUtils.calculateMatchPercentage(userGenres, otherUserGenres);

        // Assert
        expect(matchPercentage, equals(100));
      });

      test('should calculate 67% match for 2 shared genres', () {
        // Arrange
        final userGenres = ['Rock', 'Pop', 'Jazz'];
        final otherUserGenres = ['Rock', 'Pop', 'Classical'];

        // Act
        final matchPercentage = AppUtils.calculateMatchPercentage(userGenres, otherUserGenres);

        // Assert
        expect(matchPercentage, equals(67)); // (2/3) * 100 = 66.67, rounded to 67
      });

      test('should calculate 33% match for 1 shared genre', () {
        // Arrange
        final userGenres = ['Rock', 'Pop', 'Jazz'];
        final otherUserGenres = ['Rock', 'Classical', 'Electronic'];

        // Act
        final matchPercentage = AppUtils.calculateMatchPercentage(userGenres, otherUserGenres);

        // Assert
        expect(matchPercentage, equals(33)); // (1/3) * 100 = 33.33, rounded to 33
      });

      test('should calculate 0% match for no shared genres', () {
        // Arrange
        final userGenres = ['Rock', 'Pop', 'Jazz'];
        final otherUserGenres = ['Classical', 'Electronic', 'Country'];

        // Act
        final matchPercentage = AppUtils.calculateMatchPercentage(userGenres, otherUserGenres);

        // Assert
        expect(matchPercentage, equals(0));
      });

      test('should return 0% for empty genre lists', () {
        // Arrange
        final userGenres = <String>[];
        final otherUserGenres = ['Rock', 'Pop', 'Jazz'];

        // Act
        final matchPercentage1 = AppUtils.calculateMatchPercentage(userGenres, otherUserGenres);
        final matchPercentage2 = AppUtils.calculateMatchPercentage(otherUserGenres, userGenres);

        // Assert
        expect(matchPercentage1, equals(0));
        expect(matchPercentage2, equals(0));
      });

      test('should handle case sensitivity correctly', () {
        // Arrange
        final userGenres = ['Rock', 'Pop', 'Jazz'];
        final otherUserGenres = ['rock', 'pop', 'jazz']; // Different case

        // Act
        final matchPercentage = AppUtils.calculateMatchPercentage(userGenres, otherUserGenres);

        // Assert
        expect(matchPercentage, equals(0)); // Should be case sensitive
      });

      test('should handle duplicate genres correctly', () {
        // Arrange
        final userGenres = ['Rock', 'Rock', 'Pop']; // Duplicate Rock
        final otherUserGenres = ['Rock', 'Jazz', 'Classical'];

        // Act
        final matchPercentage = AppUtils.calculateMatchPercentage(userGenres, otherUserGenres);

        // Assert
        expect(matchPercentage, equals(33)); // Only 1 unique shared genre (Rock)
      });
    });

    group('Nearby Users Check', () {
      test('should return true for users within radius', () {
        // Arrange - Two points 30km apart
        const lat1 = 40.7128;
        const lng1 = -74.0060;
        const lat2 = 40.9176; // About 30km north
        const lng2 = -74.0060;
        const radiusKm = 50.0;

        // Act
        final areNearby = AppUtils.areUsersNearby(lat1, lng1, lat2, lng2, radiusKm);

        // Assert
        expect(areNearby, isTrue);
      });

      test('should return false for users outside radius', () {
        // Arrange - New York to Los Angeles (much more than 50km)
        const lat1 = 40.7128;
        const lng1 = -74.0060;
        const lat2 = 34.0522;
        const lng2 = -118.2437;
        const radiusKm = 50.0;

        // Act
        final areNearby = AppUtils.areUsersNearby(lat1, lng1, lat2, lng2, radiusKm);

        // Assert
        expect(areNearby, isFalse);
      });

      test('should return true for same location', () {
        // Arrange
        const lat = 40.7128;
        const lng = -74.0060;
        const radiusKm = 50.0;

        // Act
        final areNearby = AppUtils.areUsersNearby(lat, lng, lat, lng, radiusKm);

        // Assert
        expect(areNearby, isTrue);
      });
    });

    group('User Range Check', () {
      test('should return true for same city regardless of distance', () {
        // Arrange
        const userCity = 'New York';
        const userLat = 40.7128;
        const userLng = -74.0060;
        const otherUserCity = 'New York'; // Same city
        const otherUserLat = 34.0522; // Different coordinates (LA)
        const otherUserLng = -118.2437;

        // Act
        final isInRange = AppUtils.isUserInRange(
          userCity, userLat, userLng,
          otherUserCity, otherUserLat, otherUserLng,
        );

        // Assert
        expect(isInRange, isTrue);
      });

      test('should return true for different cities within radius', () {
        // Arrange - Close cities within 50km
        const userCity = 'Manhattan';
        const userLat = 40.7831;
        const userLng = -73.9712;
        const otherUserCity = 'Brooklyn';
        const otherUserLat = 40.6782;
        const otherUserLng = -73.9442;

        // Act
        final isInRange = AppUtils.isUserInRange(
          userCity, userLat, userLng,
          otherUserCity, otherUserLat, otherUserLng,
        );

        // Assert
        expect(isInRange, isTrue);
      });

      test('should return false for different cities outside radius', () {
        // Arrange - Far cities
        const userCity = 'New York';
        const userLat = 40.7128;
        const userLng = -74.0060;
        const otherUserCity = 'Los Angeles';
        const otherUserLat = 34.0522;
        const otherUserLng = -118.2437;

        // Act
        final isInRange = AppUtils.isUserInRange(
          userCity, userLat, userLng,
          otherUserCity, otherUserLat, otherUserLng,
        );

        // Assert
        expect(isInRange, isFalse);
      });

      test('should handle case insensitive city comparison', () {
        // Arrange
        const userCity = 'New York';
        const userLat = 40.7128;
        const userLng = -74.0060;
        const otherUserCity = 'new york'; // Different case
        const otherUserLat = 34.0522;
        const otherUserLng = -118.2437;

        // Act
        final isInRange = AppUtils.isUserInRange(
          userCity, userLat, userLng,
          otherUserCity, otherUserLat, otherUserLng,
        );

        // Assert
        expect(isInRange, isTrue);
      });

      test('should use custom radius when provided', () {
        // Arrange
        const userCity = 'City A';
        const userLat = 40.0;
        const userLng = -74.0;
        const otherUserCity = 'City B';
        const otherUserLat = 40.1; // About 11km apart
        const otherUserLng = -74.0;
        const customRadius = 10.0; // 10km radius

        // Act
        final isInRange = AppUtils.isUserInRange(
          userCity, userLat, userLng,
          otherUserCity, otherUserLat, otherUserLng,
          radiusKm: customRadius,
        );

        // Assert
        expect(isInRange, isFalse); // Should be outside 10km radius
      });
    });

    group('Spotify Error Utilities', () {
      test('should identify retryable network errors', () {
        // Arrange
        final networkError = Exception('Network connection failed');
        final timeoutError = Exception('Request timeout');
        final connectionError = Exception('Connection refused');

        // Act & Assert
        expect(AppUtils.isRetryableSpotifyError(networkError), isTrue);
        expect(AppUtils.isRetryableSpotifyError(timeoutError), isTrue);
        expect(AppUtils.isRetryableSpotifyError(connectionError), isTrue);
      });

      test('should identify retryable server errors', () {
        // Arrange
        final serverError500 = Exception('HTTP 500 Internal Server Error');
        final serverError502 = Exception('HTTP 502 Bad Gateway');
        final serverError503 = Exception('HTTP 503 Service Unavailable');
        final serverError504 = Exception('HTTP 504 Gateway Timeout');

        // Act & Assert
        expect(AppUtils.isRetryableSpotifyError(serverError500), isTrue);
        expect(AppUtils.isRetryableSpotifyError(serverError502), isTrue);
        expect(AppUtils.isRetryableSpotifyError(serverError503), isTrue);
        expect(AppUtils.isRetryableSpotifyError(serverError504), isTrue);
      });

      test('should identify retryable rate limiting errors', () {
        // Arrange
        final rateLimitError = Exception('HTTP 429 Too Many Requests');

        // Act & Assert
        expect(AppUtils.isRetryableSpotifyError(rateLimitError), isTrue);
      });

      test('should identify non-retryable errors', () {
        // Arrange
        final authError = Exception('HTTP 401 Unauthorized');
        final forbiddenError = Exception('HTTP 403 Forbidden');
        final notFoundError = Exception('HTTP 404 Not Found');

        // Act & Assert
        expect(AppUtils.isRetryableSpotifyError(authError), isFalse);
        expect(AppUtils.isRetryableSpotifyError(forbiddenError), isFalse);
        expect(AppUtils.isRetryableSpotifyError(notFoundError), isFalse);
      });

      test('should identify token errors correctly', () {
        // Arrange
        final unauthorizedError = Exception('HTTP 401 Unauthorized');
        final tokenError = Exception('Invalid token');
        final expiredError = Exception('Token expired');

        // Act & Assert
        expect(AppUtils.isTokenError(unauthorizedError), isTrue);
        expect(AppUtils.isTokenError(tokenError), isTrue);
        expect(AppUtils.isTokenError(expiredError), isTrue);
      });

      test('should provide appropriate retry delays', () {
        // Arrange
        final rateLimitError = Exception('HTTP 429 Too Many Requests');
        final networkError = Exception('Network connection failed');
        final serverError = Exception('HTTP 500 Internal Server Error');

        // Act
        final rateLimitDelay = AppUtils.getRetryDelay(rateLimitError, 1);
        final networkDelay = AppUtils.getRetryDelay(networkError, 1);
        final serverDelay = AppUtils.getRetryDelay(serverError, 1);

        // Assert
        expect(rateLimitDelay.inMinutes, equals(2)); // 2^1 minutes
        expect(networkDelay.inSeconds, equals(10)); // 2^1 * 5 seconds
        expect(serverDelay.inSeconds, equals(20)); // 2^1 * 10 seconds
      });

      test('should provide user-friendly error messages', () {
        // Arrange
        final tokenError = Exception('HTTP 401 Unauthorized');
        final rateLimitError = Exception('HTTP 429 Too Many Requests');
        final networkError = Exception('Network connection failed');
        final serverError = Exception('HTTP 500 Internal Server Error');

        // Act
        final tokenMessage = AppUtils.getSpotifyErrorMessage(tokenError);
        final rateLimitMessage = AppUtils.getSpotifyErrorMessage(rateLimitError);
        final networkMessage = AppUtils.getSpotifyErrorMessage(networkError);
        final serverMessage = AppUtils.getSpotifyErrorMessage(serverError);

        // Assert
        expect(tokenMessage, contains('Spotify connection has expired'));
        expect(rateLimitMessage, contains('rate limit reached'));
        expect(networkMessage, contains('Network error'));
        expect(serverMessage, contains('temporarily unavailable'));
      });

      test('should calculate backoff time correctly', () {
        // Arrange
        final beforeTime = DateTime.now();

        // Act
        final backoffTime1 = AppUtils.calculateBackoffTime(1);
        final backoffTime2 = AppUtils.calculateBackoffTime(2);

        // Assert
        expect(backoffTime1.isAfter(beforeTime), isTrue);
        expect(backoffTime2.isAfter(backoffTime1), isTrue);
        
        final diff1 = backoffTime1.difference(beforeTime).inMinutes;
        final diff2 = backoffTime2.difference(beforeTime).inMinutes;
        
        expect(diff1, equals(2)); // 2^1 minutes
        expect(diff2, equals(4)); // 2^2 minutes
      });
    });
  });
}