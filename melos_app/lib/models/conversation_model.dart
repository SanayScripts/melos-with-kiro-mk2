import 'package:cloud_firestore/cloud_firestore.dart';

class ConversationModel {
  final String id;
  final List<String> participantIds; // Always 2 participants
  final List<String> participantNames;
  final String lastMessage;
  final DateTime lastMessageTime;
  final Map<String, DateTime> lastReadTimes;

  ConversationModel({
    required this.id,
    required this.participantIds,
    required this.participantNames,
    required this.lastMessage,
    required this.lastMessageTime,
    required this.lastReadTimes,
  });

  // Create ConversationModel from Firestore document
  factory ConversationModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    
    // Convert lastReadTimes from Firestore format
    final lastReadTimesData = data['lastReadTimes'] as Map<String, dynamic>? ?? {};
    final lastReadTimes = <String, DateTime>{};
    lastReadTimesData.forEach((key, value) {
      if (value is Timestamp) {
        lastReadTimes[key] = value.toDate();
      }
    });

    return ConversationModel(
      id: doc.id,
      participantIds: List<String>.from(data['participantIds'] ?? []),
      participantNames: List<String>.from(data['participantNames'] ?? []),
      lastMessage: data['lastMessage'] ?? '',
      lastMessageTime: (data['lastMessageTime'] as Timestamp?)?.toDate() ?? DateTime.now(),
      lastReadTimes: lastReadTimes,
    );
  }

  // Convert ConversationModel to Firestore document
  Map<String, dynamic> toFirestore() {
    // Convert lastReadTimes to Firestore format
    final lastReadTimesData = <String, dynamic>{};
    lastReadTimes.forEach((key, value) {
      lastReadTimesData[key] = Timestamp.fromDate(value);
    });

    return {
      'participantIds': participantIds,
      'participantNames': participantNames,
      'lastMessage': lastMessage,
      'lastMessageTime': Timestamp.fromDate(lastMessageTime),
      'lastReadTimes': lastReadTimesData,
    };
  }

  // Validation methods
  bool isValid() {
    return validateParticipants() && validateLastMessage();
  }

  bool validateParticipants() {
    return participantIds.length == 2 && 
           participantNames.length == 2 &&
           participantIds.every((id) => id.isNotEmpty) &&
           participantNames.every((name) => name.isNotEmpty);
  }

  bool validateLastMessage() {
    return lastMessage.length <= 500; // Can be empty for new conversations
  }

  // Get the other participant's ID (not the current user)
  String getOtherParticipantId(String currentUserId) {
    return participantIds.firstWhere(
      (id) => id != currentUserId,
      orElse: () => '',
    );
  }

  // Get the other participant's name (not the current user)
  String getOtherParticipantName(String currentUserId) {
    final otherParticipantId = getOtherParticipantId(currentUserId);
    final index = participantIds.indexOf(otherParticipantId);
    return index != -1 && index < participantNames.length 
        ? participantNames[index] 
        : '';
  }

  // Check if user has unread messages
  bool hasUnreadMessages(String userId) {
    final lastReadTime = lastReadTimes[userId];
    if (lastReadTime == null) return true;
    return lastMessageTime.isAfter(lastReadTime);
  }

  // Create a copy with updated fields
  ConversationModel copyWith({
    String? id,
    List<String>? participantIds,
    List<String>? participantNames,
    String? lastMessage,
    DateTime? lastMessageTime,
    Map<String, DateTime>? lastReadTimes,
  }) {
    return ConversationModel(
      id: id ?? this.id,
      participantIds: participantIds ?? this.participantIds,
      participantNames: participantNames ?? this.participantNames,
      lastMessage: lastMessage ?? this.lastMessage,
      lastMessageTime: lastMessageTime ?? this.lastMessageTime,
      lastReadTimes: lastReadTimes ?? this.lastReadTimes,
    );
  }
}