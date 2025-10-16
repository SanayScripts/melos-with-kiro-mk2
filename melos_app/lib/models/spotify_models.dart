class SpotifyArtist {
  final String artistId;
  final String artistName;
  final String artistImageUrl;

  SpotifyArtist({
    required this.artistId,
    required this.artistName,
    required this.artistImageUrl,
  });

  // Getters for compatibility
  String get name => artistName;
  String get imageUrl => artistImageUrl;

  factory SpotifyArtist.fromJson(Map<String, dynamic> json) {
    return SpotifyArtist(
      artistId: json['artistId'] ?? '',
      artistName: json['artistName'] ?? '',
      artistImageUrl: json['artistImageUrl'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'artistId': artistId,
      'artistName': artistName,
      'artistImageUrl': artistImageUrl,
    };
  }
}

class SpotifyTrack {
  final String trackId;
  final String trackName;
  final String artistName;
  final String albumArt;
  final DateTime playedAt;

  SpotifyTrack({
    required this.trackId,
    required this.trackName,
    required this.artistName,
    required this.albumArt,
    required this.playedAt,
  });

  // Getter for compatibility
  String get name => trackName;

  factory SpotifyTrack.fromJson(Map<String, dynamic> json) {
    return SpotifyTrack(
      trackId: json['trackId'] ?? '',
      trackName: json['trackName'] ?? '',
      artistName: json['artistName'] ?? '',
      albumArt: json['albumArt'] ?? '',
      playedAt: DateTime.parse(json['playedAt'] ?? DateTime.now().toIso8601String()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'trackId': trackId,
      'trackName': trackName,
      'artistName': artistName,
      'albumArt': albumArt,
      'playedAt': playedAt.toIso8601String(),
    };
  }
}

class SpotifyTokens {
  final String accessToken;
  final String refreshToken;
  final DateTime expiresAt;
  final String tokenType;
  final List<String> scopes;

  SpotifyTokens({
    required this.accessToken,
    required this.refreshToken,
    required this.expiresAt,
    this.tokenType = 'Bearer',
    required this.scopes,
  });

  factory SpotifyTokens.fromJson(Map<String, dynamic> json) {
    final expiresIn = json['expires_in'] as int? ?? 3600;
    final expiresAt = DateTime.now().add(Duration(seconds: expiresIn));
    
    return SpotifyTokens(
      accessToken: json['access_token'] ?? '',
      refreshToken: json['refresh_token'] ?? '',
      expiresAt: expiresAt,
      tokenType: json['token_type'] ?? 'Bearer',
      scopes: (json['scope'] as String?)?.split(' ') ?? [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'access_token': accessToken,
      'refresh_token': refreshToken,
      'expires_at': expiresAt.toIso8601String(),
      'token_type': tokenType,
      'scope': scopes.join(' '),
    };
  }

  bool get isExpired => DateTime.now().isAfter(expiresAt.subtract(const Duration(minutes: 5)));
}