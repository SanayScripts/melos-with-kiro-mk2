import 'package:cloud_firestore/cloud_firestore.dart';

class CommunityModel {
  final String id;
  final String name;
  final String description;
  final List<String> genres; // Exactly 2 genres
  final String city;
  final String creatorId;
  final List<String> memberIds;
  final int memberCount;
  final DateTime createdAt;

  CommunityModel({
    required this.id,
    required this.name,
    required this.description,
    required this.genres,
    required this.city,
    required this.creatorId,
    required this.memberIds,
    required this.memberCount,
    required this.createdAt,
  });

  // Create CommunityModel from Firestore document
  factory CommunityModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return CommunityModel(
      id: doc.id,
      name: data['name'] ?? '',
      description: data['description'] ?? '',
      genres: List<String>.from(data['genres'] ?? []),
      city: data['city'] ?? '',
      creatorId: data['creatorId'] ?? '',
      memberIds: List<String>.from(data['memberIds'] ?? []),
      memberCount: data['memberCount'] ?? 0,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  // Convert CommunityModel to Firestore document
  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'description': description,
      'genres': genres,
      'city': city,
      'creatorId': creatorId,
      'memberIds': memberIds,
      'memberCount': memberCount,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  // Convert CommunityModel to JSON for caching
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'genres': genres,
      'city': city,
      'creatorId': creatorId,
      'memberIds': memberIds,
      'memberCount': memberCount,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  // Create CommunityModel from JSON for caching
  factory CommunityModel.fromJson(Map<String, dynamic> json) {
    return CommunityModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      genres: List<String>.from(json['genres'] ?? []),
      city: json['city'] ?? '',
      creatorId: json['creatorId'] ?? '',
      memberIds: List<String>.from(json['memberIds'] ?? []),
      memberCount: json['memberCount'] ?? 0,
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
    );
  }

  // Validation methods
  bool isValid() {
    return validateName() && 
           validateDescription() && 
           validateGenres() && 
           validateCity();
  }

  bool validateName() {
    return name.isNotEmpty && name.length <= 50;
  }

  bool validateDescription() {
    return description.isNotEmpty && description.length <= 300;
  }

  bool validateGenres() {
    return genres.length == 2 && genres.every((genre) => genre.isNotEmpty);
  }

  bool validateCity() {
    return city.isNotEmpty && city.length <= 100;
  }

  // Create a copy with updated fields
  CommunityModel copyWith({
    String? id,
    String? name,
    String? description,
    List<String>? genres,
    String? city,
    String? creatorId,
    List<String>? memberIds,
    int? memberCount,
    DateTime? createdAt,
  }) {
    return CommunityModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      genres: genres ?? this.genres,
      city: city ?? this.city,
      creatorId: creatorId ?? this.creatorId,
      memberIds: memberIds ?? this.memberIds,
      memberCount: memberCount ?? this.memberCount,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}