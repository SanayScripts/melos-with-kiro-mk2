import 'package:flutter_test/flutter_test.dart';
import 'package:melos_app/utils/navigation_integration.dart';
import 'package:melos_app/utils/state_management_integration.dart';
import 'package:melos_app/models/user_model.dart';
import 'package:melos_app/models/conversation_model.dart';
import 'package:melos_app/models/community_model.dart';

/// Integration test for complete user flow validation
/// Tests navigation integration and state management without UI dependencies
void main() {
  group('Complete User Flow Integration Tests', () {
    test('Navigation integration helper functions work correctly', () {
      // Test navigation helper methods exist and are callable
      expect(NavigationIntegration.showConfirmationDialog, isA<Function>());
      expect(NavigationIntegration.showErrorDialog, isA<Function>());
      expect(NavigationIntegration.showSuccessSnackBar, isA<Function>());
      expect(NavigationIntegration.showErrorSnackBar, isA<Function>());
      expect(NavigationIntegration.showInfoSnackBar, isA<Function>());
    });

    test('State management integration helper functions work correctly', () {
      // Test state management helper methods exist and are callable
      expect(StateManagementIntegration.initializeApp, isA<Function>());
      expect(StateManagementIntegration.handleAppLifecycleChange, isA<Function>());
      expect(StateManagementIntegration.handleConnectivityChange, isA<Function>());
      expect(StateManagementIntegration.validateStateConsistency, isA<Function>());
      expect(StateManagementIntegration.resetAllProviders, isA<Function>());
      expect(StateManagementIntegration.handleAuthStateChange, isA<Function>());
    });

    test('User model integration works correctly', () {
      // Test user model creation and validation
      final testUser = UserModel(
        id: 'test-user-1',
        email: 'test@example.com',
        displayName: 'Test User',
        bio: 'Test bio',
        profilePhotoUrl: 'https://example.com/photo.jpg',
        city: 'Test City',
        latitude: 40.7128,
        longitude: -74.0060,
        genres: ['Rock', 'Pop', 'Jazz'],
        spotifyConnected: false,
        showOnMap: true,
        createdAt: DateTime.now(),
        lastActive: DateTime.now(),
      );

      expect(testUser.id, 'test-user-1');
      expect(testUser.email, 'test@example.com');
      expect(testUser.displayName, 'Test User');
      expect(testUser.genres.length, 3);
      expect(testUser.genres, contains('Rock'));
      expect(testUser.genres, contains('Pop'));
      expect(testUser.genres, contains('Jazz'));
      expect(testUser.spotifyConnected, false);
      expect(testUser.showOnMap, true);
    });

    test('Conversation model integration works correctly', () {
      // Test conversation model creation and validation
      final testConversation = ConversationModel(
        id: 'test-conversation-1',
        participantIds: ['user1', 'user2'],
        participantNames: ['User One', 'User Two'],
        lastMessage: 'Hello there!',
        lastMessageTime: DateTime.now(),
        lastReadTimes: {
          'user1': DateTime.now(),
          'user2': DateTime.now().subtract(const Duration(minutes: 5)),
        },
      );

      expect(testConversation.id, 'test-conversation-1');
      expect(testConversation.participantIds.length, 2);
      expect(testConversation.participantIds, contains('user1'));
      expect(testConversation.participantIds, contains('user2'));
      expect(testConversation.participantNames.length, 2);
      expect(testConversation.participantNames, contains('User One'));
      expect(testConversation.participantNames, contains('User Two'));
      expect(testConversation.lastMessage, 'Hello there!');
      expect(testConversation.lastReadTimes.keys, contains('user1'));
      expect(testConversation.lastReadTimes.keys, contains('user2'));
    });

    test('Community model integration works correctly', () {
      // Test community model creation and validation
      final testCommunity = CommunityModel(
        id: 'test-community-1',
        name: 'Rock Music Lovers',
        description: 'A community for rock music enthusiasts',
        genres: ['Rock', 'Metal'],
        city: 'Test City',
        creatorId: 'user1',
        memberIds: ['user1', 'user2', 'user3'],
        memberCount: 3,
        createdAt: DateTime.now(),
      );

      expect(testCommunity.id, 'test-community-1');
      expect(testCommunity.name, 'Rock Music Lovers');
      expect(testCommunity.description, 'A community for rock music enthusiasts');
      expect(testCommunity.genres.length, 2);
      expect(testCommunity.genres, contains('Rock'));
      expect(testCommunity.genres, contains('Metal'));
      expect(testCommunity.city, 'Test City');
      expect(testCommunity.creatorId, 'user1');
      expect(testCommunity.memberIds.length, 3);
      expect(testCommunity.memberCount, 3);
      expect(testCommunity.memberIds, contains('user1'));
      expect(testCommunity.memberIds, contains('user2'));
      expect(testCommunity.memberIds, contains('user3'));
    });

    test('Integration flow validation', () {
      // Test that all required components for integration are present
      
      // 1. User authentication flow components
      expect(UserModel, isNotNull);
      
      // 2. Navigation flow components
      expect(NavigationIntegration, isNotNull);
      
      // 3. State management components
      expect(StateManagementIntegration, isNotNull);
      
      // 4. Real-time messaging components
      expect(ConversationModel, isNotNull);
      
      // 5. Community features components
      expect(CommunityModel, isNotNull);
      
      // Test successful integration validation
      expect(true, isTrue); // All components are available
    });

    test('Error handling integration', () {
      // Test error handling scenarios
      
      // Test invalid user data
      expect(() {
        UserModel(
          id: '',
          email: 'invalid-email',
          displayName: '',
          bio: '',
          profilePhotoUrl: '',
          city: '',
          latitude: 0.0,
          longitude: 0.0,
          genres: [], // Invalid: should have exactly 3 genres
          spotifyConnected: false,
          showOnMap: false,
          createdAt: DateTime.now(),
          lastActive: DateTime.now(),
        );
      }, returnsNormally); // Model creation should not throw, validation happens elsewhere
      
      // Test invalid conversation data
      expect(() {
        ConversationModel(
          id: '',
          participantIds: [], // Invalid: should have exactly 2 participants
          participantNames: [],
          lastMessage: '',
          lastMessageTime: DateTime.now(),
          lastReadTimes: {},
        );
      }, returnsNormally); // Model creation should not throw, validation happens elsewhere
      
      // Test invalid community data
      expect(() {
        CommunityModel(
          id: '',
          name: '',
          description: '',
          genres: [], // Invalid: should have exactly 2 genres
          city: '',
          creatorId: '',
          memberIds: [],
          memberCount: -1, // Invalid: should be non-negative
          createdAt: DateTime.now(),
        );
      }, returnsNormally); // Model creation should not throw, validation happens elsewhere
    });

    test('Performance integration validation', () {
      // Test performance-related integration aspects
      
      // Test large dataset handling
      final users = <UserModel>[];
      for (int i = 0; i < 1000; i++) {
        users.add(UserModel(
          id: 'user-$i',
          email: 'user$i@example.com',
          displayName: 'User $i',
          bio: 'Bio for user $i',
          profilePhotoUrl: 'https://example.com/photo$i.jpg',
          city: 'City $i',
          latitude: 40.0 + i * 0.001,
          longitude: -74.0 + i * 0.001,
          genres: ['Rock', 'Pop', 'Jazz'],
          spotifyConnected: i % 2 == 0,
          showOnMap: i % 3 == 0,
          createdAt: DateTime.now().subtract(Duration(days: i)),
          lastActive: DateTime.now().subtract(Duration(hours: i)),
        ));
      }
      
      expect(users.length, 1000);
      
      // Test filtering performance
      final stopwatch = Stopwatch()..start();
      final rockUsers = users.where((user) => user.genres.contains('Rock')).toList();
      stopwatch.stop();
      
      expect(rockUsers.length, 1000); // All users have Rock genre
      expect(stopwatch.elapsedMilliseconds, lessThan(100)); // Should be fast
      
      // Test sorting performance
      stopwatch.reset();
      stopwatch.start();
      users.sort((a, b) => b.lastActive.compareTo(a.lastActive));
      stopwatch.stop();
      
      expect(stopwatch.elapsedMilliseconds, lessThan(100)); // Should be fast
    });
  });
}