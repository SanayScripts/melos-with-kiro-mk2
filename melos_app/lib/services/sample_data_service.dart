import '../models/user_model.dart';

/// Service to provide sample data for testing and demonstration
class SampleDataService {
  static final List<UserModel> _sampleUsers = [
    UserModel(
      id: 'sample_user_1',
      email: 'arjun.nerul@example.com',
      displayName: 'Arjun Sharma',
      profilePhotoUrl: 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=150&h=150&fit=crop&crop=face',
      bio: 'Music lover from Nerul. Love indie rock and electronic music!',
      city: 'Nerul, Navi Mumbai',
      latitude: 19.0330,
      longitude: 73.0297,
      genres: ['Indie Rock', 'Electronic', 'Psychedelic'],
      spotifyConnected: true,
      showOnMap: true,
      createdAt: DateTime.now().subtract(const Duration(days: 30)),
      lastActive: DateTime.now().subtract(const Duration(hours: 2)),
    ),
    UserModel(
      id: 'sample_user_2',
      email: 'priya.sanpada@example.com',
      displayName: 'Priya Patel',
      profilePhotoUrl: 'https://images.unsplash.com/photo-1494790108755-2616b612b786?w=150&h=150&fit=crop&crop=face',
      bio: 'Bollywood and classical music enthusiast. Love discovering new artists!',
      city: 'Sanpada, Navi Mumbai',
      latitude: 19.0708,
      longitude: 73.0169,
      genres: ['Bollywood', 'Classical', 'Folk'],
      spotifyConnected: true,
      showOnMap: true,
      createdAt: DateTime.now().subtract(const Duration(days: 45)),
      lastActive: DateTime.now().subtract(const Duration(minutes: 30)),
    ),
    UserModel(
      id: 'sample_user_3',
      email: 'rahul.belapur@example.com',
      displayName: 'Rahul Desai',
      profilePhotoUrl: 'https://images.unsplash.com/photo-1472099645785-5658abf4ff4e?w=150&h=150&fit=crop&crop=face',
      bio: 'Hip-hop head and jazz lover. Always looking for the next great beat!',
      city: 'Belapur, Navi Mumbai',
      latitude: 19.0176,
      longitude: 73.0286,
      genres: ['Hip Hop', 'Jazz', 'Neo Soul'],
      spotifyConnected: true,
      showOnMap: true,
      createdAt: DateTime.now().subtract(const Duration(days: 20)),
      lastActive: DateTime.now().subtract(const Duration(hours: 1)),
    ),
  ];

  /// Get all sample users
  static List<UserModel> getSampleUsers() {
    return List.from(_sampleUsers);
  }

  /// Get sample users near a specific location
  static List<UserModel> getSampleUsersNearLocation(double latitude, double longitude, {double radiusKm = 10.0}) {
    return _sampleUsers.where((user) {
      if (user.latitude == null || user.longitude == null) return false;
      
      // Simple distance calculation (not precise but good for demo)
      final double latDiff = (user.latitude! - latitude).abs();
      final double lonDiff = (user.longitude! - longitude).abs();
      final double distance = (latDiff + lonDiff) * 111; // Rough km conversion
      
      return distance <= radiusKm;
    }).toList();
  }

  /// Get a specific sample user by ID
  static UserModel? getSampleUserById(String id) {
    try {
      return _sampleUsers.firstWhere((user) => user.id == id);
    } catch (e) {
      return null;
    }
  }

  /// Get sample users for map display
  static List<UserModel> getSampleUsersForMap() {
    return _sampleUsers.where((user) => user.showOnMap).toList();
  }

  /// Add sample users to any existing user list
  static List<UserModel> addSampleUsersToList(List<UserModel> existingUsers) {
    final List<UserModel> combinedList = List.from(existingUsers);
    
    // Only add sample users that don't already exist
    for (final sampleUser in _sampleUsers) {
      if (!combinedList.any((user) => user.id == sampleUser.id)) {
        combinedList.add(sampleUser);
      }
    }
    
    return combinedList;
  }

  /// Get sample user locations for map markers
  static List<Map<String, dynamic>> getSampleUserLocations() {
    return _sampleUsers.where((user) => user.showOnMap).map((user) => {
      'id': user.id,
      'name': user.displayName,
      'latitude': user.latitude,
      'longitude': user.longitude,
      'city': user.city,
      'profilePhotoUrl': user.profilePhotoUrl,
      'bio': user.bio,
      'topGenres': user.genres.take(3).toList(),
    }).toList();
  }
}