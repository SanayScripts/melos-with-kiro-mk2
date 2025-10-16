import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';
import '../providers/map_provider.dart';
import '../providers/auth_provider.dart';
import '../models/user_model.dart';
import '../widgets/user_map_bottom_sheet.dart';
import '../utils/constants.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  late MapProvider _mapProvider;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeMap();
    });
  }

  Future<void> _initializeMap() async {
    _mapProvider = Provider.of<MapProvider>(context, listen: false);
    if (!_isInitialized) {
      await _mapProvider.initializeMap();
      _isInitialized = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Nearby Music Lovers',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => _mapProvider.refreshMapData(),
          ),
          IconButton(
            icon: const Icon(Icons.my_location),
            onPressed: () => _mapProvider.moveCameraToCurrentLocation(),
          ),
        ],
      ),
      body: Consumer<MapProvider>(
        builder: (context, mapProvider, child) {
          // Show loading state
          if (mapProvider.isLoading && !_isInitialized) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Loading map...'),
                ],
              ),
            );
          }

          // Show error state
          if (mapProvider.error != null) {
            return _buildErrorState(mapProvider.error!);
          }

          // Show permission denied state
          if (!mapProvider.hasLocationPermission) {
            return _buildPermissionDeniedState();
          }

          // Show location service disabled state
          if (!mapProvider.isLocationServiceEnabled) {
            return _buildLocationServiceDisabledState();
          }

          // Show map
          if (mapProvider.currentPosition != null) {
            return _buildMapView(mapProvider);
          }

          // Fallback loading state
          return const Center(
            child: CircularProgressIndicator(),
          );
        },
      ),
    );
  }

  Widget _buildMapView(MapProvider mapProvider) {
    return Stack(
      children: [
        GoogleMap(
          onMapCreated: (GoogleMapController controller) {
            mapProvider.setMapController(controller);
            // Apply custom map styling
            _setMapStyle(controller);
          },
          initialCameraPosition: CameraPosition(
            target: LatLng(
              mapProvider.currentPosition!.latitude,
              mapProvider.currentPosition!.longitude,
            ),
            zoom: MapProvider.defaultZoom,
          ),
          markers: mapProvider.markers,
          onTap: (LatLng position) {
            // Hide any open bottom sheets when tapping on map
            Navigator.of(context).popUntil((route) => route.isFirst);
          },
          myLocationEnabled: true,
          myLocationButtonEnabled: false, // We have our own button
          zoomControlsEnabled: false,
          mapToolbarEnabled: false,
          compassEnabled: true,
          rotateGesturesEnabled: true,
          scrollGesturesEnabled: true,
          tiltGesturesEnabled: false, // Disable 3D tilt for better UX
          zoomGesturesEnabled: true,
          mapType: MapType.normal,

        ),
        
        // Floating info card with enhanced styling
        Positioned(
          top: 16,
          left: 16,
          right: 16,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(AppConstants.radiusL),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.15),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.people,
                  color: AppConstants.primaryPurple,
                  size: AppConstants.iconM,
                ),
                const SizedBox(width: 8),
                Text(
                  mapProvider.nearbyUsers.isEmpty
                      ? 'No music lovers nearby'
                      : '${mapProvider.nearbyUsers.length} music lover${mapProvider.nearbyUsers.length == 1 ? '' : 's'} nearby',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: mapProvider.nearbyUsers.isEmpty 
                        ? AppConstants.secondaryTextColor 
                        : AppConstants.primaryTextColor,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),

        // Empty state overlay when no users are found
        if (mapProvider.nearbyUsers.isEmpty && !mapProvider.isLoading)
          Positioned(
            bottom: 100,
            left: 24,
            right: 24,
            child: Container(
              padding: const EdgeInsets.all(AppConstants.paddingL),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppConstants.radiusL),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.location_searching,
                    size: 48,
                    color: AppConstants.lightTextColor,
                  ),
                  const SizedBox(height: AppConstants.paddingM),
                  Text(
                    AppConstants.emptyMapTitle,
                    style: AppConstants.headingSmall.copyWith(
                      color: AppConstants.secondaryTextColor,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppConstants.paddingS),
                  Text(
                    AppConstants.emptyMapMessage,
                    style: AppConstants.bodyMedium.copyWith(
                      color: AppConstants.secondaryTextColor,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppConstants.paddingM),
                  OutlinedButton(
                    onPressed: () => mapProvider.refreshMapData(),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: AppConstants.primaryPurple),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppConstants.radiusL),
                      ),
                    ),
                    child: Text(
                      'Refresh',
                      style: AppConstants.buttonTextSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        
        // Loading overlay
        if (mapProvider.isLoading)
          Container(
            color: Colors.black.withOpacity(0.3),
            child: const Center(
              child: CircularProgressIndicator(),
            ),
          ),
      ],
    );
  }

  Widget _buildErrorState(String error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.paddingL),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: AppConstants.lightTextColor,
            ),
            const SizedBox(height: AppConstants.paddingM),
            Text(
              'Oops! Something went wrong',
              style: AppConstants.headingMedium.copyWith(
                color: AppConstants.secondaryTextColor,
              ),
            ),
            const SizedBox(height: AppConstants.paddingS),
            Text(
              error,
              textAlign: TextAlign.center,
              style: AppConstants.bodyMedium.copyWith(
                color: AppConstants.secondaryTextColor,
              ),
            ),
            const SizedBox(height: AppConstants.paddingL),
            ElevatedButton(
              onPressed: () => _mapProvider.initializeMap(),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppConstants.primaryPurple,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppConstants.paddingL,
                  vertical: AppConstants.paddingM,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppConstants.radiusL),
                ),
              ),
              child: const Text(
                'Try Again',
                style: AppConstants.buttonText,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPermissionDeniedState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.paddingL),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.location_off,
              size: 64,
              color: AppConstants.lightTextColor,
            ),
            const SizedBox(height: AppConstants.paddingM),
            Text(
              'Location Permission Required',
              style: AppConstants.headingMedium.copyWith(
                color: AppConstants.secondaryTextColor,
              ),
            ),
            const SizedBox(height: AppConstants.paddingS),
            Text(
              'We need location permission to show you nearby music lovers on the map.',
              textAlign: TextAlign.center,
              style: AppConstants.bodyMedium.copyWith(
                color: AppConstants.secondaryTextColor,
              ),
            ),
            const SizedBox(height: AppConstants.paddingL),
            Column(
              children: [
                ElevatedButton(
                  onPressed: () async {
                    final granted = await _mapProvider.requestLocationPermission();
                    if (granted) {
                      await _mapProvider.initializeMap();
                    } else {
                      // Show settings dialog
                      _showPermissionSettingsDialog();
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppConstants.primaryPurple,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppConstants.paddingL,
                      vertical: AppConstants.paddingM,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppConstants.radiusL),
                    ),
                  ),
                  child: const Text(
                    'Grant Permission',
                    style: AppConstants.buttonText,
                  ),
                ),
                const SizedBox(height: AppConstants.paddingM),
                Text(
                  'Your location is only used to show nearby users and is never shared with others.',
                  textAlign: TextAlign.center,
                  style: AppConstants.caption,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLocationServiceDisabledState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.location_disabled,
              size: 64,
              color: AppConstants.lightTextColor,
            ),
            const SizedBox(height: AppConstants.paddingM),
            Text(
              'Location Services Disabled',
              style: AppConstants.headingMedium.copyWith(
                color: AppConstants.secondaryTextColor,
              ),
            ),
            const SizedBox(height: AppConstants.paddingS),
            Text(
              'Please enable location services in your device settings to see nearby users.',
              textAlign: TextAlign.center,
              style: AppConstants.bodyMedium.copyWith(
                color: AppConstants.secondaryTextColor,
              ),
            ),
            const SizedBox(height: AppConstants.paddingL),
            ElevatedButton(
              onPressed: () => _mapProvider.openLocationSettings(),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppConstants.primaryPurple,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppConstants.paddingL,
                  vertical: AppConstants.paddingM,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppConstants.radiusL),
                ),
              ),
              child: const Text(
                'Open Settings',
                style: AppConstants.buttonText,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showUserBottomSheet(UserModel user) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => UserMapBottomSheet(
        user: user,
        onViewProfile: () {
          Navigator.of(context).pop();
          // Navigate to user profile
          // This would be implemented when profile screens are created
          _navigateToUserProfile(user);
        },
        onSendMessage: () {
          Navigator.of(context).pop();
          // Navigate to chat
          // This would be implemented when messaging screens are created
          _navigateToChat(user);
        },
      ),
    );
  }

  void _navigateToUserProfile(UserModel user) {
    Navigator.of(context).pushNamed(
      '/user-profile',
      arguments: {
        'user': user,
        'isCurrentUser': false,
      },
    );
  }

  void _navigateToChat(UserModel user) {
    // TODO: Implement navigation to chat screen
    // Navigator.of(context).pushNamed('/chat', arguments: user);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Start chat with ${user.displayName}')),
    );
  }

  void _showPermissionSettingsDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Location Permission'),
        content: const Text(
          'Location permission was denied. You can enable it in your device settings to see nearby users on the map.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              _mapProvider.openLocationSettings();
            },
            child: const Text('Settings'),
          ),
        ],
      ),
    );
  }

  /// Apply custom styling to the map
  Future<void> _setMapStyle(GoogleMapController controller) async {
    try {
      // Custom map style JSON for a cleaner, music-focused appearance
      const String mapStyle = '''
      [
        {
          "featureType": "poi",
          "elementType": "labels",
          "stylers": [
            {
              "visibility": "off"
            }
          ]
        },
        {
          "featureType": "poi.business",
          "stylers": [
            {
              "visibility": "off"
            }
          ]
        },
        {
          "featureType": "road",
          "elementType": "labels.icon",
          "stylers": [
            {
              "visibility": "off"
            }
          ]
        },
        {
          "featureType": "transit",
          "stylers": [
            {
              "visibility": "off"
            }
          ]
        },
        {
          "featureType": "water",
          "elementType": "geometry.fill",
          "stylers": [
            {
              "color": "#e3f2fd"
            }
          ]
        },
        {
          "featureType": "landscape",
          "elementType": "geometry.fill",
          "stylers": [
            {
              "color": "#f8f9fa"
            }
          ]
        }
      ]
      ''';
      
      await controller.setMapStyle(mapStyle);
    } catch (e) {
      print('Error setting map style: $e');
      // Continue without custom styling if it fails
    }
  }
}