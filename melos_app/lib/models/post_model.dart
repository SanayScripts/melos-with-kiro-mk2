import 'package:cloud_firestore/cloud_firestore.dart';

class PostModel {
  final String id;
  final String authorId;
  final String authorName;
  final String text; // Max 300 characters
  final DateTime timestamp;

  PostModel({
    required this.id,
    required this.authorId,
    required this.authorName,
    required this.text,
    required this.timestamp,
  });

  // Create PostModel from Firestore document
  factory PostModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return PostModel(
      id: doc.id,
      authorId: data['authorId'] ?? '',
      authorName: data['authorName'] ?? '',
      text: data['text'] ?? '',
      timestamp: (data['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  // Convert PostModel to Firestore document
  Map<String, dynamic> toFirestore() {
    return {
      'authorId': authorId,
      'authorName': authorName,
      'text': text,
      'timestamp': Timestamp.fromDate(timestamp),
    };
  }

  // Validation methods
  bool isValid() {
    return validateText() && validateAuthor();
  }

  bool validateText() {
    return text.isNotEmpty && text.length <= 300;
  }

  bool validateAuthor() {
    return authorId.isNotEmpty && authorName.isNotEmpty;
  }

  // Create a copy with updated fields
  PostModel copyWith({
    String? id,
    String? authorId,
    String? authorName,
    String? text,
    DateTime? timestamp,
  }) {
    return PostModel(
      id: id ?? this.id,
      authorId: authorId ?? this.authorId,
      authorName: authorName ?? this.authorName,
      text: text ?? this.text,
      timestamp: timestamp ?? this.timestamp,
    );
  }
}