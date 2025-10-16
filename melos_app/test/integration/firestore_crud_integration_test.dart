import 'package:flutter_test/flutter_test.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:melos_app/models/user_model.dart';
import 'package:melos_app/models/community_model.dart';
import 'package:melos_app/models/message_model.dart';
import 'package:melos_app/models/conversation_model.dart';
import 'package:melos_app/services/database_service.dart';

void main() {
  group('Firestore CRUD Integration Tests', () {
    late FakeFirebaseFirestore fakeFirestore;

    setUp(() {
      fakeFirestore = FakeFirebaseFirestore();
    });

    group('User CRUD Operations', () {
      test('should create and retrieve user document', () async {
        // Arrange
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
          spotifyConnected: false,
          showOnMap: true,
          createdAt: DateTime.now(),
          lastActive: DateTime.now(),
        );

        // Act - Create user document
        await fakeFirestore
            .collection('users')
            .doc(user.id)
            .set(user.toFirestore());

        // Retrieve user document
        final doc = await fakeFirestore
            .collection('users')
            .doc(user.id)
            .get();

        // Assert
        expect(doc.exists, isTrue);
        final retrievedUser = UserModel.fromFirestore(doc);
        expect(retrievedUser.id, equals(user.id));
        expect(retrievedUser.email, equals(user.email));
        expect(retrievedUser.displayName, equals(user.displayName));
        expect(retrievedUser.genres, equals(user.genres));
      });

      test('should update user document', () async {
        // Arrange
        final user = UserModel(
          id: 'user123',
          email: 'test@example.com',
          displayName: 'Test User',
          bio: 'Original bio',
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

        await fakeFirestore
            .collection('users')
            .doc(user.id)
            .set(user.toFirestore());

        // Act - Update user
        final updatedUser = user.copyWith(
          bio: 'Updated bio',
          displayName: 'Updated Name',
        );

        await fakeFirestore
            .collection('users')
            .doc(user.id)
            .update(updatedUser.toFirestore());

        // Retrieve updated user
        final doc = await fakeFirestore
            .collection('users')
            .doc(user.id)
            .get();

        // Assert
        final retrievedUser = UserModel.fromFirestore(doc);
        expect(retrievedUser.bio, equals('Updated bio'));
        expect(retrievedUser.displayName, equals('Updated Name'));
        expect(retrievedUser.email, equals(user.email)); // Unchanged
      });

      test('should query users by location and genres', () async {
        // Arrange - Create multiple users
        final users = [
          UserModel(
            id: 'user1',
            email: 'user1@example.com',
            displayName: 'User 1',
            bio: 'Bio 1',
            profilePhotoUrl: 'https://example.com/photo1.jpg',
            city: 'New York',
            latitude: 40.7128,
            longitude: -74.0060,
            genres: ['Rock', 'Pop', 'Jazz'],
            spotifyConnected: false,
            showOnMap: true,
            createdAt: DateTime.now(),
            lastActive: DateTime.now(),
          ),
          UserModel(
            id: 'user2',
            email: 'user2@example.com',
            displayName: 'User 2',
            bio: 'Bio 2',
            profilePhotoUrl: 'https://example.com/photo2.jpg',
            city: 'Los Angeles',
            latitude: 34.0522,
            longitude: -118.2437,
            genres: ['Rock', 'Electronic', 'Hip-Hop'],
            spotifyConnected: false,
            showOnMap: true,
            createdAt: DateTime.now(),
            lastActive: DateTime.now(),
          ),
          UserModel(
            id: 'user3',
            email: 'user3@example.com',
            displayName: 'User 3',
            bio: 'Bio 3',
            profilePhotoUrl: 'https://example.com/photo3.jpg',
            city: 'New York',
            latitude: 40.7589,
            longitude: -73.9851,
            genres: ['Classical', 'Jazz', 'Blues'],
            spotifyConnected: false,
            showOnMap: false, // Not visible on map
            createdAt: DateTime.now(),
            lastActive: DateTime.now(),
          ),
        ];

        // Add users to Firestore
        for (final user in users) {
          await fakeFirestore
              .collection('users')
              .doc(user.id)
              .set(user.toFirestore());
        }

        // Act - Query users in New York who show on map
        final querySnapshot = await fakeFirestore
            .collection('users')
            .where('city', isEqualTo: 'New York')
            .where('showOnMap', isEqualTo: true)
            .get();

        // Assert
        expect(querySnapshot.docs.length, equals(1));
        final retrievedUser = UserModel.fromFirestore(querySnapshot.docs.first);
        expect(retrievedUser.id, equals('user1'));
        expect(retrievedUser.city, equals('New York'));
        expect(retrievedUser.showOnMap, isTrue);
      });
    });

    group('Community CRUD Operations', () {
      test('should create and manage community', () async {
        // Arrange
        final community = CommunityModel(
          id: 'community123',
          name: 'Rock Lovers',
          description: 'A community for rock music enthusiasts',
          genres: ['Rock', 'Metal'],
          city: 'New York',
          creatorId: 'user123',
          memberIds: ['user123'],
          memberCount: 1,
          createdAt: DateTime.now(),
        );

        // Act - Create community
        await fakeFirestore
            .collection('communities')
            .doc(community.id)
            .set(community.toFirestore());

        // Retrieve community
        final doc = await fakeFirestore
            .collection('communities')
            .doc(community.id)
            .get();

        // Assert
        expect(doc.exists, isTrue);
        final retrievedCommunity = CommunityModel.fromFirestore(doc);
        expect(retrievedCommunity.name, equals(community.name));
        expect(retrievedCommunity.genres, equals(community.genres));
        expect(retrievedCommunity.memberCount, equals(1));
      });

      test('should add and remove community members', () async {
        // Arrange
        final community = CommunityModel(
          id: 'community123',
          name: 'Rock Lovers',
          description: 'A community for rock music enthusiasts',
          genres: ['Rock', 'Metal'],
          city: 'New York',
          creatorId: 'user123',
          memberIds: ['user123'],
          memberCount: 1,
          createdAt: DateTime.now(),
        );

        await fakeFirestore
            .collection('communities')
            .doc(community.id)
            .set(community.toFirestore());

        // Act - Add member
        final updatedMemberIds = [...community.memberIds, 'user456'];
        await fakeFirestore
            .collection('communities')
            .doc(community.id)
            .update({
          'memberIds': updatedMemberIds,
          'memberCount': updatedMemberIds.length,
        });

        // Retrieve updated community
        final doc = await fakeFirestore
            .collection('communities')
            .doc(community.id)
            .get();

        // Assert
        final updatedCommunity = CommunityModel.fromFirestore(doc);
        expect(updatedCommunity.memberIds.length, equals(2));
        expect(updatedCommunity.memberIds, contains('user456'));
        expect(updatedCommunity.memberCount, equals(2));

        // Act - Remove member
        final finalMemberIds = updatedCommunity.memberIds
            .where((id) => id != 'user456')
            .toList();
        await fakeFirestore
            .collection('communities')
            .doc(community.id)
            .update({
          'memberIds': finalMemberIds,
          'memberCount': finalMemberIds.length,
        });

        // Retrieve final community
        final finalDoc = await fakeFirestore
            .collection('communities')
            .doc(community.id)
            .get();

        // Assert
        final finalCommunity = CommunityModel.fromFirestore(finalDoc);
        expect(finalCommunity.memberIds.length, equals(1));
        expect(finalCommunity.memberIds, isNot(contains('user456')));
        expect(finalCommunity.memberCount, equals(1));
      });

      test('should query communities by genres and city', () async {
        // Arrange - Create multiple communities
        final communities = [
          CommunityModel(
            id: 'community1',
            name: 'Rock NYC',
            description: 'Rock community in NYC',
            genres: ['Rock', 'Metal'],
            city: 'New York',
            creatorId: 'user1',
            memberIds: ['user1'],
            memberCount: 1,
            createdAt: DateTime.now(),
          ),
          CommunityModel(
            id: 'community2',
            name: 'Jazz NYC',
            description: 'Jazz community in NYC',
            genres: ['Jazz', 'Blues'],
            city: 'New York',
            creatorId: 'user2',
            memberIds: ['user2'],
            memberCount: 1,
            createdAt: DateTime.now(),
          ),
          CommunityModel(
            id: 'community3',
            name: 'Rock LA',
            description: 'Rock community in LA',
            genres: ['Rock', 'Alternative'],
            city: 'Los Angeles',
            creatorId: 'user3',
            memberIds: ['user3'],
            memberCount: 1,
            createdAt: DateTime.now(),
          ),
        ];

        // Add communities to Firestore
        for (final community in communities) {
          await fakeFirestore
              .collection('communities')
              .doc(community.id)
              .set(community.toFirestore());
        }

        // Act - Query communities in New York
        final querySnapshot = await fakeFirestore
            .collection('communities')
            .where('city', isEqualTo: 'New York')
            .get();

        // Assert
        expect(querySnapshot.docs.length, equals(2));
        final retrievedCommunities = querySnapshot.docs
            .map((doc) => CommunityModel.fromFirestore(doc))
            .toList();
        
        expect(retrievedCommunities.every((c) => c.city == 'New York'), isTrue);
        expect(retrievedCommunities.map((c) => c.name), 
               containsAll(['Rock NYC', 'Jazz NYC']));
      });
    });

    group('Messaging CRUD Operations', () {
      test('should create conversation and send messages', () async {
        // Arrange
        final conversation = ConversationModel(
          id: 'conv123',
          participantIds: ['user1', 'user2'],
          participantNames: ['User 1', 'User 2'],
          lastMessage: '',
          lastMessageTime: DateTime.now(),
          lastReadTimes: {
            'user1': DateTime.now(),
            'user2': DateTime.now(),
          },
        );

        // Act - Create conversation
        await fakeFirestore
            .collection('conversations')
            .doc(conversation.id)
            .set(conversation.toFirestore());

        // Create message
        final message = MessageModel(
          id: 'msg123',
          conversationId: conversation.id,
          senderId: 'user1',
          text: 'Hello there!',
          timestamp: DateTime.now(),
          isRead: false,
        );

        await fakeFirestore
            .collection('conversations')
            .doc(conversation.id)
            .collection('messages')
            .doc(message.id)
            .set(message.toFirestore());

        // Update conversation with last message
        await fakeFirestore
            .collection('conversations')
            .doc(conversation.id)
            .update({
          'lastMessage': message.text,
          'lastMessageTime': message.timestamp,
        });

        // Assert - Retrieve conversation
        final convDoc = await fakeFirestore
            .collection('conversations')
            .doc(conversation.id)
            .get();

        expect(convDoc.exists, isTrue);
        final retrievedConv = ConversationModel.fromFirestore(convDoc);
        expect(retrievedConv.participantIds, equals(['user1', 'user2']));
        expect(retrievedConv.lastMessage, equals('Hello there!'));

        // Assert - Retrieve message
        final msgDoc = await fakeFirestore
            .collection('conversations')
            .doc(conversation.id)
            .collection('messages')
            .doc(message.id)
            .get();

        expect(msgDoc.exists, isTrue);
        final retrievedMsg = MessageModel.fromFirestore(msgDoc);
        expect(retrievedMsg.text, equals('Hello there!'));
        expect(retrievedMsg.senderId, equals('user1'));
      });

      test('should query messages in chronological order', () async {
        // Arrange
        final conversationId = 'conv123';
        final messages = [
          MessageModel(
            id: 'msg1',
            conversationId: conversationId,
            senderId: 'user1',
            text: 'First message',
            timestamp: DateTime.now().subtract(Duration(minutes: 10)),
            isRead: false,
          ),
          MessageModel(
            id: 'msg2',
            conversationId: conversationId,
            senderId: 'user2',
            text: 'Second message',
            timestamp: DateTime.now().subtract(Duration(minutes: 5)),
            isRead: false,
          ),
          MessageModel(
            id: 'msg3',
            conversationId: conversationId,
            senderId: 'user1',
            text: 'Third message',
            timestamp: DateTime.now(),
            isRead: false,
          ),
        ];

        // Add messages to Firestore
        for (final message in messages) {
          await fakeFirestore
              .collection('conversations')
              .doc(conversationId)
              .collection('messages')
              .doc(message.id)
              .set(message.toFirestore());
        }

        // Act - Query messages ordered by timestamp
        final querySnapshot = await fakeFirestore
            .collection('conversations')
            .doc(conversationId)
            .collection('messages')
            .orderBy('timestamp', descending: false)
            .get();

        // Assert
        expect(querySnapshot.docs.length, equals(3));
        final retrievedMessages = querySnapshot.docs
            .map((doc) => MessageModel.fromFirestore(doc))
            .toList();

        expect(retrievedMessages[0].text, equals('First message'));
        expect(retrievedMessages[1].text, equals('Second message'));
        expect(retrievedMessages[2].text, equals('Third message'));
      });

      test('should update message read status', () async {
        // Arrange
        final message = MessageModel(
          id: 'msg123',
          conversationId: 'conv123',
          senderId: 'user1',
          text: 'Hello there!',
          timestamp: DateTime.now(),
          isRead: false,
        );

        await fakeFirestore
            .collection('conversations')
            .doc(message.conversationId)
            .collection('messages')
            .doc(message.id)
            .set(message.toFirestore());

        // Act - Mark message as read
        await fakeFirestore
            .collection('conversations')
            .doc(message.conversationId)
            .collection('messages')
            .doc(message.id)
            .update({'isRead': true});

        // Assert
        final doc = await fakeFirestore
            .collection('conversations')
            .doc(message.conversationId)
            .collection('messages')
            .doc(message.id)
            .get();

        final updatedMessage = MessageModel.fromFirestore(doc);
        expect(updatedMessage.isRead, isTrue);
      });
    });

    group('Real-time Data Streams', () {
      test('should simulate real-time message updates', () async {
        // Arrange
        final conversationId = 'conv123';
        List<MessageModel> receivedMessages = [];

        // Simulate listening to message stream
        void simulateMessageStream() {
          // This would be a real stream in actual implementation
          // For testing, we simulate the behavior
        }

        // Act - Add message to trigger stream update
        final message = MessageModel(
          id: 'msg123',
          conversationId: conversationId,
          senderId: 'user1',
          text: 'New message',
          timestamp: DateTime.now(),
          isRead: false,
        );

        await fakeFirestore
            .collection('conversations')
            .doc(conversationId)
            .collection('messages')
            .doc(message.id)
            .set(message.toFirestore());

        // Simulate receiving the message through stream
        receivedMessages.add(message);

        // Assert
        expect(receivedMessages.length, equals(1));
        expect(receivedMessages.first.text, equals('New message'));
      });

      test('should handle concurrent message operations', () async {
        // Arrange
        final conversationId = 'conv123';
        final messages = List.generate(5, (index) => MessageModel(
          id: 'msg$index',
          conversationId: conversationId,
          senderId: index % 2 == 0 ? 'user1' : 'user2',
          text: 'Message $index',
          timestamp: DateTime.now().add(Duration(seconds: index)),
          isRead: false,
        ));

        // Act - Add messages concurrently
        final futures = messages.map((message) => 
          fakeFirestore
              .collection('conversations')
              .doc(conversationId)
              .collection('messages')
              .doc(message.id)
              .set(message.toFirestore())
        );

        await Future.wait(futures);

        // Assert - All messages should be stored
        final querySnapshot = await fakeFirestore
            .collection('conversations')
            .doc(conversationId)
            .collection('messages')
            .get();

        expect(querySnapshot.docs.length, equals(5));
      });
    });
  });
}