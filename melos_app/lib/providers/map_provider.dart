import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'dart:ui' as ui;
import 'dart:typed_data';
import 'dart:async';
import '../models/user_model.dart';
import '../services/location_service.dart';
import '../services/database_service.dart';
import '../services/sample_data_service.dart';
import '../utils/constants.dart';

class MapProvider with ChangeNotifier {
  final LocationService _locationService = LocationService();
  final DatabaseService _databaseService = DatabaseService();

  // Map state
  GoogleMapController? _mapController;
  Position? _currentPosition;
  List<UserModel> _nearbyUsers = [];
  Set<Marker> _markers = {};
  bool _isLoading = false;
  String? _error;
  bool _hasLocationPermission = false;
  bool _isLocationServiceEnabled = false;

  // Getters
  GoogleMapController? get mapController => _mapController;
  Position? get currentPosition => _currentPosition;
  List<UserModel> get nearbyUsers => _nearbyUsers;
  Set<Marker> get markers => _markers;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get hasLocationPermission => _hasLocationPermission;
  bool get isLocationServiceEnabled => _isLocationServiceEnabled;

  // Default map settings
  static const double defaultZoom = 12.0;
  static const double nearbyRadiusKm = 50.0;

  /// Initialize map with current location
  Future<void> initializeMap() async {
    _setLoading(true);
    _setError(null);

    try {
      // Check location service status
      _isLocationServiceEnabled = await _locationService.isLocationServiceEnabled();
      if (!_isLocationServiceEnabled) {
        _setError('Location services are disabled. Please enable them in settings.');
        return;
      }

      // Check and request permissions
      _hasLocationPermission = await _locationService.requestPermission();
      if (!_hasLocationPermission) {
        _setError('Location permission is required to show nearby users.');
        return;
      }

      // Get current position
      _currentPosition = await _locationService.getCurrentPosition();
      if (_currentPosition == null) {
        _setError('Unable to get your current location.');
        return;
      }

      // Load nearby users
      await _loadNearbyUsers();

    } catch (e) {
      _setError('Failed to initialize map: ${e.toString()}');
    } finally {
      _setLoading(false);
    }
  }

  /// Set map controller when map is ready
  void setMapController(GoogleMapController controller) {
    _mapController = controller;
    notifyListeners();
  }

  /// Load nearby users and create markers
  Future<void> _loadNearbyUsers() async {
    if (_currentPosition == null) return;

    try {
      // Get all users from database
      final allUsers = await _databaseService.getAllUsers();
      
      // Add sample users to the list
      final sampleUsers = SampleDataService.getSampleUsers();
      final combinedUsers = [...allUsers, ...sampleUsers];
      
      // Filter users who have map visibility enabled and are within radius
      _nearbyUsers = _locationService.filterUsersByLocation<UserModel>(
        users: combinedUsers.where((user) => user.showOnMap).toList(),
        currentLat: _currentPosition!.latitude,
        currentLng: _currentPosition!.longitude,
        radiusKm: nearbyRadiusKm,
        getUserLat: (user) => user.latitude,
        getUserLng: (user) => user.longitude,
      );

      // Create markers for nearby users
      await _createMarkers();

    } catch (e) {
      _setError('Failed to load nearby users: ${e.toString()}');
    }
  }

  /// Create map markers for nearby users
  Future<void> _createMarkers() async {
    final Set<Marker> newMarkers = {};

    for (final user in _nearbyUsers) {
      // Create custom circular profile photo marker
      final customIcon = await _createCustomMarkerIcon(user);
      
      final marker = Marker(
        markerId: MarkerId(user.id),
        position: LatLng(user.latitude, user.longitude),
        onTap: () => _onMarkerTapped(user),
        icon: customIcon,
        // Remove info window as we use bottom sheet instead
        infoWindow: InfoWindow.noText,
      );
      newMarkers.add(marker);
    }

    _markers = newMarkers;
    notifyListeners();
  }

  /// Create custom circular profile photo marker icon
  Future<BitmapDescriptor> _createCustomMarkerIcon(UserModel user) async {
    try {
      // Create a custom marker with circular profile photo
      final ui.PictureRecorder pictureRecorder = ui.PictureRecorder();
      final Canvas canvas = Canvas(pictureRecorder);
      const double size = AppConstants.mapMarkerSize;
      const double borderWidth = 3.0;

      // Draw outer border (white background)
      final Paint borderPaint = Paint()
        ..color = Colors.white
        ..style = PaintingStyle.fill;
      canvas.drawCircle(
        const Offset(size / 2, size / 2),
        size / 2,
        borderPaint,
      );

      // Draw inner border (purple accent)
      final Paint accentPaint = Paint()
        ..color = AppConstants.primaryPurple
        ..style = PaintingStyle.fill;
      canvas.drawCircle(
        const Offset(size / 2, size / 2),
        (size / 2) - borderWidth / 2,
        accentPaint,
      );

      // Try to load and draw profile image
      try {
        final Uint8List? imageData = await _loadNetworkImage(user.profilePhotoUrl);
        if (imageData != null) {
          final ui.Codec codec = await ui.instantiateImageCodec(
            imageData,
            targetWidth: (size - borderWidth * 2).round(),
            targetHeight: (size - borderWidth * 2).round(),
          );
          final ui.FrameInfo frameInfo = await codec.getNextFrame();
          final ui.Image image = frameInfo.image;

          // Create circular clip path
          final Path clipPath = Path()
            ..addOval(Rect.fromCircle(
              center: const Offset(size / 2, size / 2),
              radius: (size / 2) - borderWidth,
            ));
          canvas.clipPath(clipPath);

          // Draw the profile image
          canvas.drawImageRect(
            image,
            Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
            Rect.fromLTWH(
              borderWidth,
              borderWidth,
              size - borderWidth * 2,
              size - borderWidth * 2,
            ),
            Paint(),
          );
        } else {
          // Draw default person icon if image fails to load
          _drawDefaultPersonIcon(canvas, size, borderWidth);
        }
      } catch (e) {
        // Draw default person icon if image loading fails
        _drawDefaultPersonIcon(canvas, size, borderWidth);
      }

      // Convert to image
      final ui.Picture picture = pictureRecorder.endRecording();
      final ui.Image image = await picture.toImage(size.round(), size.round());
      final ByteData? byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      final Uint8List pngBytes = byteData!.buffer.asUint8List();

      return BitmapDescriptor.fromBytes(pngBytes);
    } catch (e) {
      print('Error creating custom marker icon: $e');
      // Return default marker if custom creation fails
      return BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueViolet);
    }
  }

  /// Draw default person icon when profile image is not available
  void _drawDefaultPersonIcon(Canvas canvas, double size, double borderWidth) {
    // Create circular clip path for the icon area
    final Path clipPath = Path()
      ..addOval(Rect.fromCircle(
        center: Offset(size / 2, size / 2),
        radius: (size / 2) - borderWidth,
      ));
    canvas.clipPath(clipPath);

    // Fill with light gray background
    final Paint backgroundPaint = Paint()
      ..color = Colors.grey[300]!
      ..style = PaintingStyle.fill;
    canvas.drawCircle(
      Offset(size / 2, size / 2),
      (size / 2) - borderWidth,
      backgroundPaint,
    );

    // Draw person icon
    final Paint iconPaint = Paint()
      ..color = Colors.grey[600]!
      ..style = PaintingStyle.fill;

    // Draw head (circle)
    const double headRadius = 6.0;
    canvas.drawCircle(
      Offset(size / 2, size / 2 - 4),
      headRadius,
      iconPaint,
    );

    // Draw body (arc/semicircle)
    const double bodyRadius = 10.0;
    canvas.drawArc(
      Rect.fromCircle(
        center: Offset(size / 2, size / 2 + 8),
        radius: bodyRadius,
      ),
      -3.14159, // Start from left (π radians)
      3.14159,  // Draw semicircle (π radians)
      false,
      iconPaint,
    );
  }

  /// Load network image and return bytes
  Future<Uint8List?> _loadNetworkImage(String url) async {
    try {
      final response = await NetworkAssetBundle(Uri.parse(url)).load(url);
      return response.buffer.asUint8List();
    } catch (e) {
      // Try alternative method using cached network image
      try {
        final imageProvider = CachedNetworkImageProvider(url);
        final ImageStream stream = imageProvider.resolve(const ImageConfiguration());
        final Completer<ui.Image> completer = Completer<ui.Image>();
        
        late ImageStreamListener listener;
        listener = ImageStreamListener((ImageInfo info, bool _) {
          completer.complete(info.image);
          stream.removeListener(listener);
        }, onError: (exception, stackTrace) {
          completer.completeError(exception);
          stream.removeListener(listener);
        });
        
        stream.addListener(listener);
        final ui.Image image = await completer.future;
        
        final ByteData? byteData = await image.toByteData(format: ui.ImageByteFormat.png);
        return byteData?.buffer.asUint8List();
      } catch (e) {
        print('Failed to load network image: $e');
        return null;
      }
    }
  }

  /// Handle marker tap
  void _onMarkerTapped(UserModel user) {
    // This will be handled by the UI layer
    // The UI can listen to this through a callback or stream
    notifyListeners();
  }

  /// Refresh map data
  Future<void> refreshMapData() async {
    if (_currentPosition != null) {
      _setLoading(true);
      await _loadNearbyUsers();
      _setLoading(false);
    } else {
      await initializeMap();
    }
  }

  /// Move camera to specific location
  Future<void> moveCameraToLocation(double latitude, double longitude, {double? zoom}) async {
    if (_mapController != null) {
      await _mapController!.animateCamera(
        CameraUpdate.newLatLngZoom(
          LatLng(latitude, longitude),
          zoom ?? defaultZoom,
        ),
      );
    }
  }

  /// Move camera to current location
  Future<void> moveCameraToCurrentLocation() async {
    if (_currentPosition != null && _mapController != null) {
      await moveCameraToLocation(
        _currentPosition!.latitude,
        _currentPosition!.longitude,
      );
    }
  }

  /// Get user by marker ID
  UserModel? getUserByMarkerId(String markerId) {
    try {
      return _nearbyUsers.firstWhere((user) => user.id == markerId);
    } catch (e) {
      return null;
    }
  }

  /// Check if location permission is granted
  Future<bool> checkLocationPermission() async {
    _hasLocationPermission = await _locationService.hasLocationPermission();
    notifyListeners();
    return _hasLocationPermission;
  }

  /// Request location permission
  Future<bool> requestLocationPermission() async {
    _hasLocationPermission = await _locationService.requestPermission();
    notifyListeners();
    return _hasLocationPermission;
  }

  /// Open location settings
  Future<bool> openLocationSettings() async {
    return await _locationService.openLocationSettings();
  }

  /// Get distance to user
  double getDistanceToUser(UserModel user) {
    if (_currentPosition == null) return 0.0;
    
    return _locationService.calculateDistance(
      _currentPosition!.latitude,
      _currentPosition!.longitude,
      user.latitude,
      user.longitude,
    );
  }

  /// Update current user's map visibility
  Future<void> updateMapVisibility(String userId, bool showOnMap) async {
    try {
      await _databaseService.updateMapVisibility(userId, showOnMap);
      // Refresh map data to reflect changes
      await refreshMapData();
    } catch (e) {
      _setError('Failed to update map visibility: ${e.toString()}');
    }
  }

  /// Check if user has enabled location services and permissions
  Future<bool> checkLocationAvailability() async {
    try {
      _isLocationServiceEnabled = await _locationService.isLocationServiceEnabled();
      _hasLocationPermission = await _locationService.hasLocationPermission();
      
      notifyListeners();
      return _isLocationServiceEnabled && _hasLocationPermission;
    } catch (e) {
      _setError('Failed to check location availability: ${e.toString()}');
      return false;
    }
  }

  /// Private helper methods
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String? error) {
    _error = error;
    notifyListeners();
  }

  // Methods for state management integration
  
  /// Initialize provider (for state management integration)
  void initialize() {
    // Initialize map if not already done
    if (_currentPosition == null) {
      initializeMap();
    }
  }

  /// Reset provider state (for state management integration)
  Future<void> reset() async {
    _nearbyUsers.clear();
    _markers.clear();
    _currentPosition = null;
    _mapController = null;
    _error = null;
    _isLoading = false;
    _hasLocationPermission = false;
    _isLocationServiceEnabled = false;
    notifyListeners();
  }

  /// Cleanup resources (for state management integration)
  void cleanup() {
    _nearbyUsers.clear();
    _markers.clear();
    _error = null;
    notifyListeners();
  }

  /// Dispose resources
  @override
  void dispose() {
    _mapController?.dispose();
    super.dispose();
  }
}