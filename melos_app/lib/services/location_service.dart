import 'dart:math';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class LocationService {
  static const double _earthRadiusKm = 6371.0;
  
  /// Request location permissions from the user
  Future<bool> requestPermission() async {
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          return false;
        }
      }
      
      if (permission == LocationPermission.deniedForever) {
        return false;
      }
      
      return permission == LocationPermission.whileInUse || 
             permission == LocationPermission.always;
    } catch (e) {
      print('Error requesting location permission: $e');
      return false;
    }
  }
  
  /// Check if location services are enabled on the device
  Future<bool> isLocationServiceEnabled() async {
    try {
      return await Geolocator.isLocationServiceEnabled();
    } catch (e) {
      print('Error checking location service status: $e');
      return false;
    }
  }
  
  /// Get current position with error handling
  Future<Position?> getCurrentPosition() async {
    try {
      // Check if location services are enabled
      bool serviceEnabled = await isLocationServiceEnabled();
      if (!serviceEnabled) {
        throw Exception('Location services are disabled');
      }
      
      // Check permissions
      bool hasPermission = await requestPermission();
      if (!hasPermission) {
        throw Exception('Location permissions are denied');
      }
      
      // Get current position with timeout and accuracy settings
      Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 10),
        ),
      );
      
      return position;
    } catch (e) {
      print('Error getting current position: $e');
      return null;
    }
  }
  
  /// Calculate distance between two points using Haversine formula
  double calculateDistance(double lat1, double lng1, double lat2, double lng2) {
    // Convert latitude and longitude from degrees to radians
    double lat1Rad = lat1 * (pi / 180);
    double lng1Rad = lng1 * (pi / 180);
    double lat2Rad = lat2 * (pi / 180);
    double lng2Rad = lng2 * (pi / 180);
    
    // Calculate differences
    double dLat = lat2Rad - lat1Rad;
    double dLng = lng2Rad - lng1Rad;
    
    // Apply Haversine formula
    double a = sin(dLat / 2) * sin(dLat / 2) +
        cos(lat1Rad) * cos(lat2Rad) * sin(dLng / 2) * sin(dLng / 2);
    double c = 2 * atan2(sqrt(a), sqrt(1 - a));
    
    // Calculate distance in kilometers
    return _earthRadiusKm * c;
  }
  
  /// Get city name from coordinates using reverse geocoding
  Future<String?> getCityFromCoordinates(double latitude, double longitude) async {
    try {
      // Using OpenStreetMap Nominatim API for reverse geocoding (free)
      final url = 'https://nominatim.openstreetmap.org/reverse?'
          'format=json&lat=$latitude&lon=$longitude&zoom=10&addressdetails=1';
      
      final response = await http.get(
        Uri.parse(url),
        headers: {
          'User-Agent': 'MELOS-App/1.0.0', // Required by Nominatim
        },
      ).timeout(const Duration(seconds: 10));
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final address = data['address'];
        
        // Try to get city from various possible fields
        String? city = address['city'] ?? 
                      address['town'] ?? 
                      address['village'] ?? 
                      address['municipality'] ?? 
                      address['county'];
        
        return city;
      }
    } catch (e) {
      print('Error getting city from coordinates: $e');
    }
    return null;
  }
  
  /// Filter users based on location and distance
  List<T> filterUsersByLocation<T>({
    required List<T> users,
    required double currentLat,
    required double currentLng,
    required double radiusKm,
    required double Function(T) getUserLat,
    required double Function(T) getUserLng,
  }) {
    return users.where((user) {
      double userLat = getUserLat(user);
      double userLng = getUserLng(user);
      
      double distance = calculateDistance(
        currentLat, 
        currentLng, 
        userLat, 
        userLng
      );
      
      return distance <= radiusKm;
    }).toList();
  }
  
  /// Get users within a specific city (for privacy-focused matching)
  List<T> filterUsersByCity<T>({
    required List<T> users,
    required String targetCity,
    required String Function(T) getUserCity,
  }) {
    return users.where((user) {
      String userCity = getUserCity(user).toLowerCase().trim();
      String target = targetCity.toLowerCase().trim();
      return userCity == target;
    }).toList();
  }
  
  /// Check if location permissions are granted
  Future<bool> hasLocationPermission() async {
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      return permission == LocationPermission.whileInUse || 
             permission == LocationPermission.always;
    } catch (e) {
      print('Error checking location permission: $e');
      return false;
    }
  }
  
  /// Open location settings if permissions are denied forever
  Future<bool> openLocationSettings() async {
    try {
      return await Geolocator.openLocationSettings();
    } catch (e) {
      print('Error opening location settings: $e');
      return false;
    }
  }
  
  /// Get location permission status
  Future<LocationPermission> getLocationPermissionStatus() async {
    try {
      return await Geolocator.checkPermission();
    } catch (e) {
      print('Error getting location permission status: $e');
      return LocationPermission.denied;
    }
  }
  
  /// Validate coordinates
  bool isValidCoordinate(double? latitude, double? longitude) {
    if (latitude == null || longitude == null) return false;
    return latitude >= -90 && latitude <= 90 && 
           longitude >= -180 && longitude <= 180;
  }
  
  /// Get approximate coordinates for a city (for privacy)
  /// This would typically use a city database or geocoding service
  Future<Map<String, double>?> getCityCoordinates(String cityName) async {
    try {
      // Using OpenStreetMap Nominatim API for geocoding
      final url = 'https://nominatim.openstreetmap.org/search?'
          'format=json&q=${Uri.encodeComponent(cityName)}&limit=1&addressdetails=1';
      
      final response = await http.get(
        Uri.parse(url),
        headers: {
          'User-Agent': 'MELOS-App/1.0.0',
        },
      ).timeout(const Duration(seconds: 10));
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data.isNotEmpty) {
          final result = data[0];
          return {
            'latitude': double.parse(result['lat']),
            'longitude': double.parse(result['lon']),
          };
        }
      }
    } catch (e) {
      print('Error getting city coordinates: $e');
    }
    return null;
  }
}