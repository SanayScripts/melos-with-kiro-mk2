import 'package:cloud_firestore/cloud_firestore.dart';
import 'spotify_models.dart';

class MusicProfileModel {
  final String userId;
  final List<SpotifyArtist> topArtists; // Max 10
  final List<SpotifyTrack> recentTracks; // Max 10
  final DateTime lastUpdated;

  MusicProfileModel({
    required this.userId,
    required this.topArtists,
    required this.recentTracks,
    required this.lastUpdated,
  });

  // Create MusicProfileModel from Firestore document
  factory MusicProfileModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return MusicProfileModel(
      userId: doc.id,
      topArtists: (data['topArtists'] as List<dynamic>?)
          ?.map((artist) => SpotifyArtist.fromJson(artist as Map<String, dynamic>))
          .toList() ?? [],
      recentTracks: (data['recentTracks'] as List<dynamic>?)
          ?.map((track) => SpotifyTrack.fromJson(track as Map<String, dynamic>))
          .toList() ?? [],
      lastUpdated: (data['lastUpdated'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  // Convert MusicProfileModel to Firestore document
  Map<String, dynamic> toFirestore() {
    return {
      'topArtists': topArtists.map((artist) => artist.toJson()).toList(),
      'recentTracks': recentTracks.map((track) => track.toJson()).toList(),
      'lastUpdated': Timestamp.fromDate(lastUpdated),
    };
  }

  // Convert MusicProfileModel to JSON for caching
  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'topArtists': topArtists.map((artist) => artist.toJson()).toList(),
      'recentTracks': recentTracks.map((track) => track.toJson()).toList(),
      'lastUpdated': lastUpdated.toIso8601String(),
    };
  }

  // Create MusicProfileModel from JSON for caching
  factory MusicProfileModel.fromJson(Map<String, dynamic> json) {
    return MusicProfileModel(
      userId: json['userId'] ?? '',
      topArtists: (json['topArtists'] as List<dynamic>?)
          ?.map((artist) => SpotifyArtist.fromJson(artist as Map<String, dynamic>))
          .toList() ?? [],
      recentTracks: (json['recentTracks'] as List<dynamic>?)
          ?.map((track) => SpotifyTrack.fromJson(track as Map<String, dynamic>))
          .toList() ?? [],
      lastUpdated: DateTime.parse(json['lastUpdated'] ?? DateTime.now().toIso8601String()),
    );
  }

  // Validation methods
  bool isValid() {
    return validateArtistCount() && validateTrackCount();
  }

  bool validateArtistCount() {
    return topArtists.length <= 10;
  }

  bool validateTrackCount() {
    return recentTracks.length <= 10;
  }

  // Check if data needs refresh (older than 7 days)
  bool needsRefresh() {
    return DateTime.now().difference(lastUpdated).inDays >= 7;
  }

  // Create a copy with updated fields
  MusicProfileModel copyWith({
    String? userId,
    List<SpotifyArtist>? topArtists,
    List<SpotifyTrack>? recentTracks,
    DateTime? lastUpdated,
  }) {
    return MusicProfileModel(
      userId: userId ?? this.userId,
      topArtists: topArtists ?? this.topArtists,
      recentTracks: recentTracks ?? this.recentTracks,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }
}