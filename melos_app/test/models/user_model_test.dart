import 'package:flutter_test/flutter_test.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:melos_app/models/user_model.dart';

void main() {
  group('UserModel Tests', () {
    late FakeFirebaseFirestore fakeFirestore;

    setUp(() {
      fakeFirestore = FakeFirebaseFirestore();
    });

    group('Constructor and Properties', () {
      test('should create UserModel with all required properties', () {
        // Arrange
        final createdAt = DateTime.now();
        final lastActive = DateTime.now();
        
        // Act
        final user = UserModel(
          id: 'user123',
          email: 'test@example.com',
          displayName: 'Test User',
          bio: 'Test bio',
          profilePhotoUrl: 'https://example.com/photo.jpg',
          city: 'New York',
          latitude: 40.7128,
          longitude: -74.0060,
          genres: ['Rock', 'Pop', 'Jazz'],
          spotifyUserId: 'spotify123',
          spotifyAccessToken: 'encrypted_token',
          spotifyRefreshToken: 'encrypted_refresh',
          spotifyConnected: true,
          showOnMap: true,
          createdAt: createdAt,
          lastActive: lastActive,
        );

        // Assert
        expect(user.id, equals('user123'));
        expect(user.email, equals('test@example.com'));
        expect(user.displayName, equals('Test User'));
        expect(user.bio, equals('Test bio'));
        expect(user.profilePhotoUrl, equals('https://example.com/photo.jpg'));
        expect(user.city, equals('New York'));
        expect(user.latitude, equals(40.7128));
        expect(user.longitude, equals(-74.0060));
        expect(user.genres, equals(['Rock', 'Pop', 'Jazz']));
        expect(user.spotifyUserId, equals('spotify123'));
        expect(user.spotifyAccessToken, equals('encrypted_token'));
        expect(user.spotifyRefreshToken, equals('encrypted_refresh'));
        expect(user.spotifyConnected, isTrue);
        expect(user.showOnMap, isTrue);
        expect(user.createdAt, equals(createdAt));
        expect(user.lastActive, equals(lastActive));
      });
    });

    group('Firestore Serialization', () {
      test('should convert to Firestore document correctly', () {
        // Arrange
        final createdAt = DateTime.now();
        final lastActive = DateTime.now();
        final user = UserModel(
          id: 'user123',
          email: 'test@example.com',
          displayName: 'Test User',
          bio: 'Test bio',
          profilePhotoUrl: 'https://example.com/photo.jpg',
          city: 'New York',
          latitude: 40.7128,
          longitude: -74.0060,
          genres: ['Rock', 'Pop', 'Jazz'],
          spotifyUserId: 'spotify123',
          spotifyAccessToken: 'encrypted_token',
          spotifyRefreshToken: 'encrypted_refresh',
          spotifyConnected: true,
          showOnMap: true,
          createdAt: createdAt,
          lastActive: lastActive,
        );

        // Act
        final firestoreData = user.toFirestore();

        // Assert
        expect(firestoreData['email'], equals('test@example.com'));
        expect(firestoreData['displayName'], equals('Test User'));
        expect(firestoreData['bio'], equals('Test bio'));
        expect(firestoreData['profilePhotoUrl'], equals('https://example.com/photo.jpg'));
        expect(firestoreData['city'], equals('New York'));
        expect(firestoreData['latitude'], equals(40.7128));
        expect(firestoreData['longitude'], equals(-74.0060));
        expect(firestoreData['genres'], equals(['Rock', 'Pop', 'Jazz']));
        expect(firestoreData['spotifyUserId'], equals('spotify123'));
        expect(firestoreData['spotifyAccessToken'], equals('encrypted_token'));
        expect(firestoreData['spotifyRefreshToken'], equals('encrypted_refresh'));
        expect(firestoreData['spotifyConnected'], isTrue);
        expect(firestoreData['showOnMap'], isTrue);
        expect(firestoreData['createdAt'], isA<Timestamp>());
        expect(firestoreData['lastActive'], isA<Timestamp>());
      });

      test('should create UserModel from Firestore document correctly', () async {
        // Arrange
        final createdAt = DateTime.now();
        final lastActive = DateTime.now();
        final docData = {
          'email': 'test@example.com',
          'displayName': 'Test User',
          'bio': 'Test bio',
          'profilePhotoUrl': 'https://example.com/photo.jpg',
          'city': 'New York',
          'latitude': 40.7128,
          'longitude': -74.0060,
          'genres': ['Rock', 'Pop', 'Jazz'],
          'spotifyUserId': 'spotify123',
          'spotifyAccessToken': 'encrypted_token',
          'spotifyRefreshToken': 'encrypted_refresh',
          'spotifyConnected': true,
          'showOnMap': true,
          'createdAt': Timestamp.fromDate(createdAt),
          'lastActive': Timestamp.fromDate(lastActive),
        };

        // Add document to fake Firestore
        await fakeFirestore.collection('users').doc('user123').set(docData);
        final doc = await fakeFirestore.collection('users').doc('user123').get();

        // Act
        final user = UserModel.fromFirestore(doc);

        // Assert
        expect(user.id, equals('user123'));
        expect(user.email, equals('test@example.com'));
        expect(user.displayName, equals('Test User'));
        expect(user.bio, equals('Test bio'));
        expect(user.profilePhotoUrl, equals('https://example.com/photo.jpg'));
        expect(user.city, equals('New York'));
        expect(user.latitude, equals(40.7128));
        expect(user.longitude, equals(-74.0060));
        expect(user.genres, equals(['Rock', 'Pop', 'Jazz']));
        expect(user.spotifyUserId, equals('spotify123'));
        expect(user.spotifyAccessToken, equals('encrypted_token'));
        expect(user.spotifyRefreshToken, equals('encrypted_refresh'));
        expect(user.spotifyConnected, isTrue);
        expect(user.showOnMap, isTrue);
        expect(user.createdAt.millisecondsSinceEpoch, 
               closeTo(createdAt.millisecondsSinceEpoch, 1000));
        expect(user.lastActive.millisecondsSinceEpoch, 
               closeTo(lastActive.millisecondsSinceEpoch, 1000));
      });

      test('should handle missing fields in Firestore document', () async {
        // Arrange
        final docData = {
          'email': 'test@example.com',
          'displayName': 'Test User',
          // Missing optional fields
        };

        await fakeFirestore.collection('users').doc('user123').set(docData);
        final doc = await fakeFirestore.collection('users').doc('user123').get();

        // Act
        final user = UserModel.fromFirestore(doc);

        // Assert
        expect(user.id, equals('user123'));
        expect(user.email, equals('test@example.com'));
        expect(user.displayName, equals('Test User'));
        expect(user.bio, equals(''));
        expect(user.profilePhotoUrl, equals(''));
        expect(user.city, equals(''));
        expect(user.latitude, equals(0.0));
        expect(user.longitude, equals(0.0));
        expect(user.genres, equals([]));
        expect(user.spotifyUserId, isNull);
        expect(user.spotifyAccessToken, isNull);
        expect(user.spotifyRefreshToken, isNull);
        expect(user.spotifyConnected, isFalse);
        expect(user.showOnMap, isTrue);
        expect(user.createdAt, isA<DateTime>());
        expect(user.lastActive, isA<DateTime>());
      });
    });

    group('Validation Methods', () {
      test('should validate genres correctly', () {
        // Arrange
        final validUser = UserModel(
          id: 'user123',
          email: 'test@example.com',
          displayName: 'Test User',
          bio: 'Test bio',
          profilePhotoUrl: 'https://example.com/photo.jpg',
          city: 'New York',
          latitude: 40.7128,
          longitude: -74.0060,
          genres: ['Rock', 'Pop', 'Jazz'], // Exactly 3 genres
          spotifyConnected: false,
          showOnMap: true,
          createdAt: DateTime.now(),
          lastActive: DateTime.now(),
        );

        final invalidUser = validUser.copyWith(genres: ['Rock', 'Pop']); // Only 2 genres

        // Act & Assert
        expect(validUser.validateGenres(), isTrue);
        expect(invalidUser.validateGenres(), isFalse);
      });

      test('should validate display name correctly', () {
        // Arrange
        final validUser = UserModel(
          id: 'user123',
          email: 'test@example.com',
          displayName: 'Test User', // Valid length
          bio: 'Test bio',
          profilePhotoUrl: 'https://example.com/photo.jpg',
          city: 'New York',
          latitude: 40.7128,
          longitude: -74.0060,
          genres: ['Rock', 'Pop', 'Jazz'],
          spotifyConnected: false,
          showOnMap: true,
          createdAt: DateTime.now(),
          lastActive: DateTime.now(),
        );

        final emptyNameUser = validUser.copyWith(displayName: '');
        final longNameUser = validUser.copyWith(displayName: 'A' * 51); // Too long

        // Act & Assert
        expect(validUser.validateDisplayName(), isTrue);
        expect(emptyNameUser.validateDisplayName(), isFalse);
        expect(longNameUser.validateDisplayName(), isFalse);
      });

      test('should validate bio correctly', () {
        // Arrange
        final validUser = UserModel(
          id: 'user123',
          email: 'test@example.com',
          displayName: 'Test User',
          bio: 'A' * 500, // Max length
          profilePhotoUrl: 'https://example.com/photo.jpg',
          city: 'New York',
          latitude: 40.7128,
          longitude: -74.0060,
          genres: ['Rock', 'Pop', 'Jazz'],
          spotifyConnected: false,
          showOnMap: true,
          createdAt: DateTime.now(),
          lastActive: DateTime.now(),
        );

        final longBioUser = validUser.copyWith(bio: 'A' * 501); // Too long

        // Act & Assert
        expect(validUser.validateBio(), isTrue);
        expect(longBioUser.validateBio(), isFalse);
      });

      test('should validate email correctly', () {
        // Arrange
        final validUser = UserModel(
          id: 'user123',
          email: 'test@example.com',
          displayName: 'Test User',
          bio: 'Test bio',
          profilePhotoUrl: 'https://example.com/photo.jpg',
          city: 'New York',
          latitude: 40.7128,
          longitude: -74.0060,
          genres: ['Rock', 'Pop', 'Jazz'],
          spotifyConnected: false,
          showOnMap: true,
          createdAt: DateTime.now(),
          lastActive: DateTime.now(),
        );

        final invalidEmailUser = validUser.copyWith(email: 'invalid-email');
        final emptyEmailUser = validUser.copyWith(email: '');

        // Act & Assert
        expect(validUser.validateEmail(), isTrue);
        expect(invalidEmailUser.validateEmail(), isFalse);
        expect(emptyEmailUser.validateEmail(), isFalse);
      });

      test('should validate city correctly', () {
        // Arrange
        final validUser = UserModel(
          id: 'user123',
          email: 'test@example.com',
          displayName: 'Test User',
          bio: 'Test bio',
          profilePhotoUrl: 'https://example.com/photo.jpg',
          city: 'New York',
          latitude: 40.7128,
          longitude: -74.0060,
          genres: ['Rock', 'Pop', 'Jazz'],
          spotifyConnected: false,
          showOnMap: true,
          createdAt: DateTime.now(),
          lastActive: DateTime.now(),
        );

        final emptyCityUser = validUser.copyWith(city: '');
        final longCityUser = validUser.copyWith(city: 'A' * 101); // Too long

        // Act & Assert
        expect(validUser.validateCity(), isTrue);
        expect(emptyCityUser.validateCity(), isFalse);
        expect(longCityUser.validateCity(), isFalse);
      });

      test('should validate complete user correctly', () {
        // Arrange
        final validUser = UserModel(
          id: 'user123',
          email: 'test@example.com',
          displayName: 'Test User',
          bio: 'Test bio',
          profilePhotoUrl: 'https://example.com/photo.jpg',
          city: 'New York',
          latitude: 40.7128,
          longitude: -74.0060,
          genres: ['Rock', 'Pop', 'Jazz'],
          spotifyConnected: false,
          showOnMap: true,
          createdAt: DateTime.now(),
          lastActive: DateTime.now(),
        );

        final invalidUser = validUser.copyWith(
          email: 'invalid-email',
          genres: ['Rock'], // Only 1 genre
        );

        // Act & Assert
        expect(validUser.isValid(), isTrue);
        expect(invalidUser.isValid(), isFalse);
      });
    });

    group('copyWith Method', () {
      test('should create copy with updated fields', () {
        // Arrange
        final originalUser = UserModel(
          id: 'user123',
          email: 'test@example.com',
          displayName: 'Test User',
          bio: 'Test bio',
          profilePhotoUrl: 'https://example.com/photo.jpg',
          city: 'New York',
          latitude: 40.7128,
          longitude: -74.0060,
          genres: ['Rock', 'Pop', 'Jazz'],
          spotifyConnected: false,
          showOnMap: true,
          createdAt: DateTime.now(),
          lastActive: DateTime.now(),
        );

        // Act
        final updatedUser = originalUser.copyWith(
          displayName: 'Updated User',
          city: 'Los Angeles',
          spotifyConnected: true,
        );

        // Assert
        expect(updatedUser.id, equals(originalUser.id));
        expect(updatedUser.email, equals(originalUser.email));
        expect(updatedUser.displayName, equals('Updated User'));
        expect(updatedUser.bio, equals(originalUser.bio));
        expect(updatedUser.city, equals('Los Angeles'));
        expect(updatedUser.spotifyConnected, isTrue);
        expect(updatedUser.genres, equals(originalUser.genres));
      });

      test('should keep original values when no updates provided', () {
        // Arrange
        final originalUser = UserModel(
          id: 'user123',
          email: 'test@example.com',
          displayName: 'Test User',
          bio: 'Test bio',
          profilePhotoUrl: 'https://example.com/photo.jpg',
          city: 'New York',
          latitude: 40.7128,
          longitude: -74.0060,
          genres: ['Rock', 'Pop', 'Jazz'],
          spotifyConnected: false,
          showOnMap: true,
          createdAt: DateTime.now(),
          lastActive: DateTime.now(),
        );

        // Act
        final copiedUser = originalUser.copyWith();

        // Assert
        expect(copiedUser.id, equals(originalUser.id));
        expect(copiedUser.email, equals(originalUser.email));
        expect(copiedUser.displayName, equals(originalUser.displayName));
        expect(copiedUser.bio, equals(originalUser.bio));
        expect(copiedUser.city, equals(originalUser.city));
        expect(copiedUser.spotifyConnected, equals(originalUser.spotifyConnected));
        expect(copiedUser.genres, equals(originalUser.genres));
      });
    });
  });
}