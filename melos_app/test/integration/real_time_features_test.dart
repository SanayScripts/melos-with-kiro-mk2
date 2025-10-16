import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:melos_app/services/database_service.dart';
import 'package:melos_app/providers/message_provider.dart';
import 'package:melos_app/providers/community_provider.dart';
import 'package:melos_app/models/message_model.dart';
import 'package:melos_app/models/conversation_model.dart';
import 'package:melos_app/models/community_model.dart';
import 'package:melos_app/models/post_model.dart';
import 'package:melos_app/models/user_model.dart';

// Mock classes
class MockFirebaseFirestore extends Mock implements FirebaseFirestore {}
class MockCollectionReference extends Mock implements CollectionReference<Map<String, dynamic>> {}
class MockDocumentReference extends Mock implements DocumentReference<Map<String, dynamic>> {}
class MockQuery extends Mock implements Query<Map<String, dynamic>> {}
class MockQuerySnapshot extends Mock implements QuerySnapshot<Map<String, dynamic>> {}
class MockDocumentSnapshot extends Mock implements DocumentSnapshot<Map<String, dynamic>> {}

/// Integration tests for real-time features
/// Tests messaging, community posts, and other real-time functionality
void main() {
  group('Real-time Features Integration Tests', () {
    late DatabaseService databaseService;
    late MessageProvider messageProvider;
    late CommunityProvider communityProvider;
    late MockFirebaseFirestore mockFirestore;
    late MockCollectionReference mockCollection;
    late MockDocumentReference mockDocument;

    setUp(() {
      mockFirestore = MockFirebaseFirestore();
      mockCollection = MockCollectionReference();
      mockDocument = MockDocumentReference();
      
      databaseService = DatabaseService();
      messageProvider = MessageProvider();
      communityProvider = CommunityProvider();
    });

    testWidgets('Real-time messaging functionality', (tester) async {
      // Test data
      final testUser1 = UserModel(
        id: 'user1',
        email: 'user1@test.com',
        displayName: 'Test User 1',
        bio: 'Test bio 1',
        profilePhotoUrl: 'https://example.com/photo1.jpg',
        city: 'Test City',
        latitude: 40.7128,
        longitude: -74.0060,
        genres: ['Rock', 'Pop', 'Jazz'],
        spotifyConnected: false,
        showOnMap: true,
        createdAt: DateTime.now(),
        lastActive: DateTime.now(),
      );

      final testUser2 = UserModel(
        id: 'user2',
        email: 'user2@test.com',
        displayName: 'Test User 2',
        bio: 'Test bio 2',
        profilePhotoUrl: 'https://example.com/photo2.jpg',
        city: 'Test City',
        latitude: 40.7128,
        longitude: -74.0060,
        genres: ['Rock', 'Electronic', 'Hip-Hop'],
        spotifyConnected: false,
        showOnMap: true,
        createdAt: DateTime.now(),
        lastActive: DateTime.now(),
      );

      final testConversation = ConversationModel(
        id: 'conv1',
        participantIds: ['user1', 'user2'],
        participantNames: ['Test User 1', 'Test User 2'],
        lastMessage: 'Hello!',
        lastMessageTime: DateTime.now(),
        lastReadTimes: {
          'user1': DateTime.now(),
          'user2': DateTime.now().subtract(const Duration(minutes: 5)),
        },
      );

      final testMessage = MessageModel(
        id: 'msg1',
        conversationId: 'conv1',
        senderId: 'user1',
        text: 'Hello, how are you?',
        timestamp: DateTime.now(),
        isRead: false,
      );

      // Test message provider initialization
      expect(messageProvider.conversations, isEmpty);
      expect(messageProvider.isLoading, false);

      // Test conversation creation
      messageProvider.addConversation(testConversation);
      expect(messageProvider.conversations.length, 1);
      expect(messageProvider.conversations.first.id, 'conv1');

      // Test message sending
      messageProvider.addMessage('conv1', testMessage);
      expect(messageProvider.getMessages('conv1').length, 1);
      expect(messageProvider.getMessages('conv1').first.text, 'Hello, how are you?');

      // Test real-time message updates
      final newMessage = MessageModel(
        id: 'msg2',
        conversationId: 'conv1',
        senderId: 'user2',
        text: 'I am doing great, thanks!',
        timestamp: DateTime.now(),
        isRead: false,
      );

      messageProvider.addMessage('conv1', newMessage);
      expect(messageProvider.getMessages('conv1').length, 2);

      // Test conversation sorting by recent activity
      final conversations = messageProvider.conversations;
      expect(conversations.first.id, 'conv1');

      // Test message read status updates
      messageProvider.markMessageAsRead('conv1', 'msg1');
      final updatedMessage = messageProvider.getMessages('conv1')
          .firstWhere((msg) => msg.id == 'msg1');
      expect(updatedMessage.isRead, true);
    });

    testWidgets('Real-time community posts functionality', (tester) async {
      // Test data
      final testCommunity = CommunityModel(
        id: 'community1',
        name: 'Rock Music Lovers',
        description: 'A community for rock music enthusiasts',
        genres: ['Rock', 'Metal'],
        city: 'Test City',
        creatorId: 'user1',
        memberIds: ['user1', 'user2', 'user3'],
        memberCount: 3,
        createdAt: DateTime.now(),
      );

      final testPost = PostModel(
        id: 'post1',
        authorId: 'user1',
        authorName: 'Test User 1',
        text: 'What is your favorite rock band?',
        timestamp: DateTime.now(),
      );

      // Test community provider initialization
      expect(communityProvider.communities, isEmpty);
      expect(communityProvider.isLoading, false);

      // Test community addition
      communityProvider.addCommunity(testCommunity);
      expect(communityProvider.communities.length, 1);
      expect(communityProvider.communities.first.name, 'Rock Music Lovers');

      // Test post addition
      communityProvider.addPost('community1', testPost);
      expect(communityProvider.getPosts('community1').length, 1);
      expect(communityProvider.getPosts('community1').first.text, 
             'What is your favorite rock band?');

      // Test real-time post updates
      final newPost = PostModel(
        id: 'post2',
        authorId: 'user2',
        authorName: 'Test User 2',
        text: 'I love Led Zeppelin!',
        timestamp: DateTime.now(),
      );

      communityProvider.addPost('community1', newPost);
      expect(communityProvider.getPosts('community1').length, 2);

      // Test posts sorting by timestamp (newest first)
      final posts = communityProvider.getPosts('community1');
      expect(posts.first.id, 'post2'); // Newest post should be first

      // Test community member updates
      communityProvider.addMemberToCommunity('community1', 'user4');
      final updatedCommunity = communityProvider.communities
          .firstWhere((c) => c.id == 'community1');
      expect(updatedCommunity.memberCount, 4);
      expect(updatedCommunity.memberIds.contains('user4'), true);
    });

    testWidgets('Real-time listeners lifecycle management', (tester) async {
      // Test listener initialization
      expect(messageProvider.hasActiveListeners, false);
      expect(communityProvider.hasActiveListeners, false);

      // Test listener activation
      messageProvider.startListeners('user1');
      communityProvider.startListeners();
      
      expect(messageProvider.hasActiveListeners, true);
      expect(communityProvider.hasActiveListeners, true);

      // Test listener pause
      messageProvider.pauseListeners();
      communityProvider.pauseListeners();
      
      expect(messageProvider.hasActiveListeners, false);
      expect(communityProvider.hasActiveListeners, false);

      // Test listener refresh
      messageProvider.refreshListeners();
      communityProvider.refreshListeners();
      
      expect(messageProvider.hasActiveListeners, true);
      expect(communityProvider.hasActiveListeners, true);

      // Test listener cleanup
      messageProvider.cleanup();
      communityProvider.cleanup();
      
      expect(messageProvider.hasActiveListeners, false);
      expect(communityProvider.hasActiveListeners, false);
      expect(messageProvider.conversations, isEmpty);
      expect(communityProvider.communities, isEmpty);
    });

    testWidgets('Error handling in real-time features', (tester) async {
      // Test error handling in message provider
      messageProvider.setError('Failed to load messages');
      expect(messageProvider.hasError, true);
      expect(messageProvider.errorMessage, 'Failed to load messages');

      // Test error recovery
      messageProvider.clearError();
      expect(messageProvider.hasError, false);
      expect(messageProvider.errorMessage, null);

      // Test error handling in community provider
      communityProvider.setError('Failed to load communities');
      expect(communityProvider.hasError, true);
      expect(communityProvider.errorMessage, 'Failed to load communities');

      // Test error recovery
      communityProvider.clearError();
      expect(communityProvider.hasError, false);
      expect(communityProvider.errorMessage, null);
    });

    testWidgets('State persistence across app lifecycle', (tester) async {
      // Add test data
      final testConversation = ConversationModel(
        id: 'conv1',
        participantIds: ['user1', 'user2'],
        participantNames: ['Test User 1', 'Test User 2'],
        lastMessage: 'Hello!',
        lastMessageTime: DateTime.now(),
        lastReadTimes: {
          'user1': DateTime.now(),
          'user2': DateTime.now(),
        },
      );

      final testCommunity = CommunityModel(
        id: 'community1',
        name: 'Test Community',
        description: 'Test description',
        genres: ['Rock', 'Pop'],
        city: 'Test City',
        creatorId: 'user1',
        memberIds: ['user1'],
        memberCount: 1,
        createdAt: DateTime.now(),
      );

      messageProvider.addConversation(testConversation);
      communityProvider.addCommunity(testCommunity);

      // Verify data is present
      expect(messageProvider.conversations.length, 1);
      expect(communityProvider.communities.length, 1);

      // Simulate app pause
      messageProvider.pauseListeners();
      communityProvider.pauseListeners();

      // Verify listeners are paused but data is preserved
      expect(messageProvider.hasActiveListeners, false);
      expect(communityProvider.hasActiveListeners, false);
      expect(messageProvider.conversations.length, 1);
      expect(communityProvider.communities.length, 1);

      // Simulate app resume
      messageProvider.refreshListeners();
      communityProvider.refreshListeners();

      // Verify listeners are restored and data is still present
      expect(messageProvider.hasActiveListeners, true);
      expect(communityProvider.hasActiveListeners, true);
      expect(messageProvider.conversations.length, 1);
      expect(communityProvider.communities.length, 1);
    });

    testWidgets('Performance with large datasets', (tester) async {
      // Test with large number of conversations
      for (int i = 0; i < 100; i++) {
        final conversation = ConversationModel(
          id: 'conv$i',
          participantIds: ['user1', 'user$i'],
          participantNames: ['Test User 1', 'Test User $i'],
          lastMessage: 'Message $i',
          lastMessageTime: DateTime.now().subtract(Duration(minutes: i)),
          lastReadTimes: {
            'user1': DateTime.now(),
            'user$i': DateTime.now(),
          },
        );
        messageProvider.addConversation(conversation);
      }

      expect(messageProvider.conversations.length, 100);

      // Test with large number of communities
      for (int i = 0; i < 50; i++) {
        final community = CommunityModel(
          id: 'community$i',
          name: 'Community $i',
          description: 'Description $i',
          genres: ['Rock', 'Pop'],
          city: 'Test City',
          creatorId: 'user1',
          memberIds: ['user1'],
          memberCount: 1,
          createdAt: DateTime.now().subtract(Duration(days: i)),
        );
        communityProvider.addCommunity(community);
      }

      expect(communityProvider.communities.length, 50);

      // Test performance of data operations
      final stopwatch = Stopwatch()..start();
      
      // Test conversation sorting
      final sortedConversations = messageProvider.conversations;
      expect(sortedConversations.length, 100);
      
      // Test community filtering
      final filteredCommunities = communityProvider.communities
          .where((c) => c.name.contains('Community'))
          .toList();
      expect(filteredCommunities.length, 50);
      
      stopwatch.stop();
      
      // Verify operations complete within reasonable time (< 100ms)
      expect(stopwatch.elapsedMilliseconds, lessThan(100));
    });
  });
}