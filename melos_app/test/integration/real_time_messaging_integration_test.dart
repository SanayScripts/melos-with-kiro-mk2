import 'package:flutter_test/flutter_test.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:melos_app/models/message_model.dart';
import 'package:melos_app/models/conversation_model.dart';
import 'dart:async';

void main() {
  group('Real-time Messaging Integration Tests', () {
    late FakeFirebaseFirestore fakeFirestore;

    setUp(() {
      fakeFirestore = FakeFirebaseFirestore();
    });

    group('Message Stream Integration', () {
      test('should simulate real-time message delivery', () async {
        // Arrange
        final conversationId = 'conv123';
        final messages = <MessageModel>[];
        final messageController = StreamController<List<MessageModel>>();

        // Simulate message stream listener
        void simulateMessageListener() {
          messageController.stream.listen((newMessages) {
            messages.clear();
            messages.addAll(newMessages);
          });
        }

        simulateMessageListener();

        // Act - Simulate receiving messages
        final message1 = MessageModel(
          id: 'msg1',
          conversationId: conversationId,
          senderId: 'user1',
          text: 'Hello!',
          timestamp: DateTime.now(),
          isRead: false,
        );

        final message2 = MessageModel(
          id: 'msg2',
          conversationId: conversationId,
          senderId: 'user2',
          text: 'Hi there!',
          timestamp: DateTime.now().add(Duration(seconds: 1)),
          isRead: false,
        );

        // Simulate stream updates
        messageController.add([message1]);
        await Future.delayed(Duration(milliseconds: 10));
        
        expect(messages.length, equals(1));
        expect(messages.first.text, equals('Hello!'));

        messageController.add([message1, message2]);
        await Future.delayed(Duration(milliseconds: 10));

        // Assert
        expect(messages.length, equals(2));
        expect(messages.last.text, equals('Hi there!'));

        await messageController.close();
      });

      test('should handle message ordering in real-time', () async {
        // Arrange
        final conversationId = 'conv123';
        final receivedMessages = <MessageModel>[];

        // Simulate out-of-order message arrival
        final messages = [
          MessageModel(
            id: 'msg3',
            conversationId: conversationId,
            senderId: 'user1',
            text: 'Third message',
            timestamp: DateTime.now().add(Duration(seconds: 2)),
            isRead: false,
          ),
          MessageModel(
            id: 'msg1',
            conversationId: conversationId,
            senderId: 'user1',
            text: 'First message',
            timestamp: DateTime.now(),
            isRead: false,
          ),
          MessageModel(
            id: 'msg2',
            conversationId: conversationId,
            senderId: 'user2',
            text: 'Second message',
            timestamp: DateTime.now().add(Duration(seconds: 1)),
            isRead: false,
          ),
        ];

        // Act - Add messages in random order
        for (final message in messages) {
          await fakeFirestore
              .collection('conversations')
              .doc(conversationId)
              .collection('messages')
              .doc(message.id)
              .set(message.toFirestore());
        }

        // Simulate ordering by timestamp
        final querySnapshot = await fakeFirestore
            .collection('conversations')
            .doc(conversationId)
            .collection('messages')
            .orderBy('timestamp')
            .get();

        final orderedMessages = querySnapshot.docs
            .map((doc) => MessageModel.fromFirestore(doc))
            .toList();

        // Assert
        expect(orderedMessages.length, equals(3));
        expect(orderedMessages[0].text, equals('First message'));
        expect(orderedMessages[1].text, equals('Second message'));
        expect(orderedMessages[2].text, equals('Third message'));
      });

      test('should handle concurrent message sending', () async {
        // Arrange
        final conversationId = 'conv123';
        final user1Messages = List.generate(5, (index) => MessageModel(
          id: 'user1_msg$index',
          conversationId: conversationId,
          senderId: 'user1',
          text: 'User1 message $index',
          timestamp: DateTime.now().add(Duration(milliseconds: index * 100)),
          isRead: false,
        ));

        final user2Messages = List.generate(5, (index) => MessageModel(
          id: 'user2_msg$index',
          conversationId: conversationId,
          senderId: 'user2',
          text: 'User2 message $index',
          timestamp: DateTime.now().add(Duration(milliseconds: index * 100 + 50)),
          isRead: false,
        ));

        // Act - Send messages concurrently
        final allMessages = [...user1Messages, ...user2Messages];
        final futures = allMessages.map((message) =>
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

        expect(querySnapshot.docs.length, equals(10));

        // Verify messages from both users are present
        final retrievedMessages = querySnapshot.docs
            .map((doc) => MessageModel.fromFirestore(doc))
            .toList();

        final user1Count = retrievedMessages
            .where((msg) => msg.senderId == 'user1')
            .length;
        final user2Count = retrievedMessages
            .where((msg) => msg.senderId == 'user2')
            .length;

        expect(user1Count, equals(5));
        expect(user2Count, equals(5));
      });
    });

    group('Conversation Updates Integration', () {
      test('should update conversation metadata on new message', () async {
        // Arrange
        final conversation = ConversationModel(
          id: 'conv123',
          participantIds: ['user1', 'user2'],
          participantNames: ['User 1', 'User 2'],
          lastMessage: '',
          lastMessageTime: DateTime.now().subtract(Duration(hours: 1)),
          lastReadTimes: {
            'user1': DateTime.now().subtract(Duration(hours: 2)),
            'user2': DateTime.now().subtract(Duration(hours: 2)),
          },
        );

        await fakeFirestore
            .collection('conversations')
            .doc(conversation.id)
            .set(conversation.toFirestore());

        // Act - Send new message
        final newMessage = MessageModel(
          id: 'msg123',
          conversationId: conversation.id,
          senderId: 'user1',
          text: 'New message!',
          timestamp: DateTime.now(),
          isRead: false,
        );

        await fakeFirestore
            .collection('conversations')
            .doc(conversation.id)
            .collection('messages')
            .doc(newMessage.id)
            .set(newMessage.toFirestore());

        // Update conversation metadata
        await fakeFirestore
            .collection('conversations')
            .doc(conversation.id)
            .update({
          'lastMessage': newMessage.text,
          'lastMessageTime': newMessage.timestamp,
        });

        // Assert
        final updatedDoc = await fakeFirestore
            .collection('conversations')
            .doc(conversation.id)
            .get();

        final updatedConversation = ConversationModel.fromFirestore(updatedDoc);
        expect(updatedConversation.lastMessage, equals('New message!'));
        expect(updatedConversation.lastMessageTime.isAfter(conversation.lastMessageTime), isTrue);
      });

      test('should handle read status updates', () async {
        // Arrange
        final conversation = ConversationModel(
          id: 'conv123',
          participantIds: ['user1', 'user2'],
          participantNames: ['User 1', 'User 2'],
          lastMessage: '',
          lastMessageTime: DateTime.now(),
          lastReadTimes: {
            'user1': DateTime.now(),
          },
        );

        await fakeFirestore
            .collection('conversations')
            .doc(conversation.id)
            .set(conversation.toFirestore());

        final message = MessageModel(
          id: 'msg123',
          conversationId: conversation.id,
          senderId: 'user1',
          text: 'Test message',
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

        // Update conversation read time
        await fakeFirestore
            .collection('conversations')
            .doc(message.conversationId)
            .update({
          'lastReadTimes.user2': DateTime.now(),
        });

        // Assert
        final messageDoc = await fakeFirestore
            .collection('conversations')
            .doc(message.conversationId)
            .collection('messages')
            .doc(message.id)
            .get();

        final updatedMessage = MessageModel.fromFirestore(messageDoc);
        expect(updatedMessage.isRead, isTrue);

        final conversationDoc = await fakeFirestore
            .collection('conversations')
            .doc(message.conversationId)
            .get();

        final updatedConversation = ConversationModel.fromFirestore(conversationDoc);
        expect(updatedConversation.lastReadTimes.containsKey('user2'), isTrue);
      });
    });

    group('Message Validation Integration', () {
      test('should validate message content before sending', () {
        // Test message validation logic
        String? validateMessage(String text) {
          if (text.trim().isEmpty) {
            return 'Message cannot be empty';
          }
          if (text.length > 500) {
            return 'Message too long (max 500 characters)';
          }
          return null;
        }

        expect(validateMessage(''), equals('Message cannot be empty'));
        expect(validateMessage('   '), equals('Message cannot be empty'));
        expect(validateMessage('A' * 501), equals('Message too long (max 500 characters)'));
        expect(validateMessage('Valid message'), isNull);
        expect(validateMessage('A' * 500), isNull);
      });

      test('should sanitize message content', () {
        // Test message sanitization
        String sanitizeMessage(String text) {
          return text.trim()
              .replaceAll(RegExp(r'\s+'), ' ') // Replace multiple spaces with single space
              .replaceAll(RegExp(r'[^\w\s.,!?-]'), ''); // Remove special characters except basic punctuation
        }

        expect(sanitizeMessage('  Hello   world  '), equals('Hello world'));
        expect(sanitizeMessage('Hello@#\$%world'), equals('Helloworld'));
        expect(sanitizeMessage('Hello, world!'), equals('Hello, world!'));
      });

      test('should handle message timestamps correctly', () {
        // Test timestamp handling
        final now = DateTime.now();
        final message1Time = now;
        final message2Time = now.add(Duration(milliseconds: 1));

        bool isMessageNewer(DateTime time1, DateTime time2) {
          return time1.isAfter(time2);
        }

        expect(isMessageNewer(message2Time, message1Time), isTrue);
        expect(isMessageNewer(message1Time, message2Time), isFalse);
      });
    });

    group('Connection State Integration', () {
      test('should handle offline message queuing', () async {
        // Test offline message handling
        final offlineMessages = <MessageModel>[];
        bool isOnline = false;

        // Simulate sending message while offline
        final message = MessageModel(
          id: 'msg123',
          conversationId: 'conv123',
          senderId: 'user1',
          text: 'Offline message',
          timestamp: DateTime.now(),
          isRead: false,
        );

        if (!isOnline) {
          offlineMessages.add(message);
        }

        expect(offlineMessages.length, equals(1));

        // Simulate coming back online
        isOnline = true;
        if (isOnline && offlineMessages.isNotEmpty) {
          // Process queued messages
          for (final queuedMessage in offlineMessages) {
            await fakeFirestore
                .collection('conversations')
                .doc(queuedMessage.conversationId)
                .collection('messages')
                .doc(queuedMessage.id)
                .set(queuedMessage.toFirestore());
          }
          offlineMessages.clear();
        }

        expect(offlineMessages.length, equals(0));

        // Verify message was sent
        final doc = await fakeFirestore
            .collection('conversations')
            .doc('conv123')
            .collection('messages')
            .doc('msg123')
            .get();

        expect(doc.exists, isTrue);
      });

      test('should handle connection state changes', () {
        // Test connection state management
        bool isConnected = true;
        List<String> connectionEvents = [];

        void onConnectionChange(bool connected) {
          isConnected = connected;
          connectionEvents.add(connected ? 'connected' : 'disconnected');
        }

        // Simulate connection loss
        onConnectionChange(false);
        expect(isConnected, isFalse);
        expect(connectionEvents.last, equals('disconnected'));

        // Simulate reconnection
        onConnectionChange(true);
        expect(isConnected, isTrue);
        expect(connectionEvents.last, equals('connected'));
        expect(connectionEvents.length, equals(2));
      });
    });

    group('Performance Integration', () {
      test('should handle large message history efficiently', () async {
        // Test performance with large message sets
        final conversationId = 'conv123';
        final messageCount = 100;

        // Create large number of messages
        final messages = List.generate(messageCount, (index) => MessageModel(
          id: 'msg$index',
          conversationId: conversationId,
          senderId: index % 2 == 0 ? 'user1' : 'user2',
          text: 'Message $index',
          timestamp: DateTime.now().add(Duration(seconds: index)),
          isRead: false,
        ));

        // Add messages to Firestore
        for (final message in messages) {
          await fakeFirestore
              .collection('conversations')
              .doc(conversationId)
              .collection('messages')
              .doc(message.id)
              .set(message.toFirestore());
        }

        // Test pagination query
        final pageSize = 20;
        final querySnapshot = await fakeFirestore
            .collection('conversations')
            .doc(conversationId)
            .collection('messages')
            .orderBy('timestamp', descending: true)
            .limit(pageSize)
            .get();

        expect(querySnapshot.docs.length, equals(pageSize));

        // Verify most recent messages are returned first
        final retrievedMessages = querySnapshot.docs
            .map((doc) => MessageModel.fromFirestore(doc))
            .toList();

        expect(retrievedMessages.first.text, equals('Message ${messageCount - 1}'));
        expect(retrievedMessages.last.text, equals('Message ${messageCount - pageSize}'));
      });

      test('should optimize real-time listener performance', () {
        // Test listener optimization strategies
        final activeConversations = <String>{'conv1', 'conv2', 'conv3'};
        final listeners = <String, StreamSubscription>{};

        // Simulate creating listeners only for active conversations
        for (final conversationId in activeConversations) {
          // In real implementation, this would be a Firestore listener
          final controller = StreamController<List<MessageModel>>();
          listeners[conversationId] = controller.stream.listen((_) {});
        }

        expect(listeners.length, equals(3));

        // Simulate cleanup when conversation becomes inactive
        activeConversations.remove('conv2');
        listeners['conv2']?.cancel();
        listeners.remove('conv2');

        expect(listeners.length, equals(2));
        expect(listeners.containsKey('conv2'), isFalse);
      });
    });
  });
}