import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String id;
  final String email;
  final String displayName;
  final String bio;
  final String profilePhotoUrl;
  final String city;
  final double latitude;
  final double longitude;
  final List<String> genres; // Exactly 3 genres
  final String? spotifyUserId;
  final String? spotifyAccessToken; // Encrypted
  final String? spotifyRefreshToken; // Encrypted
  final bool spotifyConnected;
  final bool showOnMap;
  final DateTime createdAt;
  final DateTime lastActive;

  UserModel({
    required this.id,
    required this.email,
    required this.displayName,
    required this.bio,
    required this.profilePhotoUrl,
    required this.city,
    required this.latitude,
    required this.longitude,
    required this.genres,
    this.spotifyUserId,
    this.spotifyAccessToken,
    this.spotifyRefreshToken,
    required this.spotifyConnected,
    required this.showOnMap,
    required this.createdAt,
    required this.lastActive,
  });

  // Create UserModel from Firestore document
  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return UserModel(
      id: doc.id,
      email: data['email'] ?? '',
      displayName: data['displayName'] ?? '',
      bio: data['bio'] ?? '',
      profilePhotoUrl: data['profilePhotoUrl'] ?? '',
      city: data['city'] ?? '',
      latitude: (data['latitude'] ?? 0.0).toDouble(),
      longitude: (data['longitude'] ?? 0.0).toDouble(),
      genres: List<String>.from(data['genres'] ?? []),
      spotifyUserId: data['spotifyUserId'],
      spotifyAccessToken: data['spotifyAccessToken'],
      spotifyRefreshToken: data['spotifyRefreshToken'],
      spotifyConnected: data['spotifyConnected'] ?? false,
      showOnMap: data['showOnMap'] ?? true,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      lastActive: (data['lastActive'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  // Convert UserModel to Firestore document
  Map<String, dynamic> toFirestore() {
    return {
      'email': email,
      'displayName': displayName,
      'bio': bio,
      'profilePhotoUrl': profilePhotoUrl,
      'city': city,
      'latitude': latitude,
      'longitude': longitude,
      'genres': genres,
      'spotifyUserId': spotifyUserId,
      'spotifyAccessToken': spotifyAccessToken,
      'spotifyRefreshToken': spotifyRefreshToken,
      'spotifyConnected': spotifyConnected,
      'showOnMap': showOnMap,
      'createdAt': Timestamp.fromDate(createdAt),
      'lastActive': Timestamp.fromDate(lastActive),
    };
  }

  // Convert UserModel to JSON for caching
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'displayName': displayName,
      'bio': bio,
      'profilePhotoUrl': profilePhotoUrl,
      'city': city,
      'latitude': latitude,
      'longitude': longitude,
      'genres': genres,
      'spotifyUserId': spotifyUserId,
      'spotifyAccessToken': spotifyAccessToken,
      'spotifyRefreshToken': spotifyRefreshToken,
      'spotifyConnected': spotifyConnected,
      'showOnMap': showOnMap,
      'createdAt': createdAt.toIso8601String(),
      'lastActive': lastActive.toIso8601String(),
    };
  }

  // Create UserModel from JSON for caching
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] ?? '',
      email: json['email'] ?? '',
      displayName: json['displayName'] ?? '',
      bio: json['bio'] ?? '',
      profilePhotoUrl: json['profilePhotoUrl'] ?? '',
      city: json['city'] ?? '',
      latitude: (json['latitude'] ?? 0.0).toDouble(),
      longitude: (json['longitude'] ?? 0.0).toDouble(),
      genres: List<String>.from(json['genres'] ?? []),
      spotifyUserId: json['spotifyUserId'],
      spotifyAccessToken: json['spotifyAccessToken'],
      spotifyRefreshToken: json['spotifyRefreshToken'],
      spotifyConnected: json['spotifyConnected'] ?? false,
      showOnMap: json['showOnMap'] ?? true,
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
      lastActive: DateTime.parse(json['lastActive'] ?? DateTime.now().toIso8601String()),
    );
  }

  // Validation methods
  bool isValid() {
    return validateGenres() && 
           validateDisplayName() && 
           validateBio() && 
           validateEmail() &&
           validateCity();
  }

  bool validateGenres() {
    return genres.length == 3 && genres.every((genre) => genre.isNotEmpty);
  }

  bool validateDisplayName() {
    return displayName.isNotEmpty && displayName.length <= 50;
  }

  bool validateBio() {
    return bio.length <= 500;
  }

  bool validateEmail() {
    return email.isNotEmpty && email.contains('@');
  }

  bool validateCity() {
    return city.isNotEmpty && city.length <= 100;
  }

  // Create a copy with updated fields
  UserModel copyWith({
    String? id,
    String? email,
    String? displayName,
    String? bio,
    String? profilePhotoUrl,
    String? city,
    double? latitude,
    double? longitude,
    List<String>? genres,
    String? spotifyUserId,
    String? spotifyAccessToken,
    String? spotifyRefreshToken,
    bool? spotifyConnected,
    bool? showOnMap,
    DateTime? createdAt,
    DateTime? lastActive,
  }) {
    return UserModel(
      id: id ?? this.id,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      bio: bio ?? this.bio,
      profilePhotoUrl: profilePhotoUrl ?? this.profilePhotoUrl,
      city: city ?? this.city,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      genres: genres ?? this.genres,
      spotifyUserId: spotifyUserId ?? this.spotifyUserId,
      spotifyAccessToken: spotifyAccessToken ?? this.spotifyAccessToken,
      spotifyRefreshToken: spotifyRefreshToken ?? this.spotifyRefreshToken,
      spotifyConnected: spotifyConnected ?? this.spotifyConnected,
      showOnMap: showOnMap ?? this.showOnMap,
      createdAt: createdAt ?? this.createdAt,
      lastActive: lastActive ?? this.lastActive,
    );
  }
}