import 'package:flutter/material.dart';
import '../../services/location_service.dart';
import '../../utils/constants.dart';
import '../../widgets/loading_widgets.dart';

/// Fourth onboarding step: Request location permissions
class LocationPermissionScreen extends StatefulWidget {
  final VoidCallback onNext;

  const LocationPermissionScreen({
    super.key,
    required this.onNext,
  });

  @override
  State<LocationPermissionScreen> createState() => _LocationPermissionScreenState();
}

class _LocationPermissionScreenState extends State<LocationPermissionScreen> {
  final _locationService = LocationService();
  bool _isRequesting = false;
  bool _permissionGranted = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _checkCurrentPermission();
  }

  Future<void> _checkCurrentPermission() async {
    try {
      final hasPermission = await _locationService.hasLocationPermission();
      setState(() {
        _permissionGranted = hasPermission;
      });
    } catch (e) {
      // Handle error silently, user can still request permission
    }
  }

  Future<void> _requestLocationPermission() async {
    setState(() {
      _isRequesting = true;
      _errorMessage = null;
    });

    try {
      final hasPermission = await _locationService.requestPermission();
      
      setState(() {
        _permissionGranted = hasPermission;
      });

      if (hasPermission) {
        // Show success message briefly
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Location permission granted!'),
              backgroundColor: AppConstants.successColor,
            ),
          );
          
          // Wait a moment then proceed
          await Future.delayed(const Duration(milliseconds: 500));
          widget.onNext();
        }
      } else {
        setState(() {
          _errorMessage = 'Location permission is required to find nearby music lovers. You can enable it later in settings.';
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Failed to request location permission. Please try again.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isRequesting = false;
        });
      }
    }
  }

  void _openAppSettings() async {
    await _locationService.openLocationSettings();
  }

  void _skipForNow() {
    widget.onNext();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppConstants.paddingL),
      child: Column(
        children: [
          // Location illustration
          Expanded(
            flex: 2,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Location icon
                Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppConstants.primaryPurple,
                        AppConstants.lightPurple,
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(AppConstants.radiusXL),
                    boxShadow: [
                      BoxShadow(
                        color: AppConstants.primaryPurple.withValues(alpha: 0.3),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.location_on,
                    size: 60,
                    color: Colors.white,
                  ),
                ),
                
                const SizedBox(height: AppConstants.paddingXL),
                
                Text(
                  'Find Music Lovers Nearby',
                  style: AppConstants.headingMedium.copyWith(
                    color: AppConstants.primaryTextColor,
                  ),
                  textAlign: TextAlign.center,
                ),
                
                const SizedBox(height: AppConstants.paddingM),
                
                Text(
                  'Enable location access to discover music lovers in your area and see them on the map.',
                  style: AppConstants.bodyMedium.copyWith(
                    color: AppConstants.secondaryTextColor,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          
          // Benefits list
          Expanded(
            flex: 1,
            child: Column(
              children: [
                _buildBenefit(
                  Icons.map_outlined,
                  'Interactive Map',
                  'See nearby music lovers on an interactive map',
                ),
                
                const SizedBox(height: AppConstants.paddingM),
                
                _buildBenefit(
                  Icons.people_outline,
                  'Local Connections',
                  'Connect with people in your city and area',
                ),
                
                const SizedBox(height: AppConstants.paddingM),
                
                _buildBenefit(
                  Icons.privacy_tip_outlined,
                  'Privacy Protected',
                  'Your exact location is never shared, only city-level',
                ),
              ],
            ),
          ),
          
          // Error message
          if (_errorMessage != null) ...[
            Container(
              padding: const EdgeInsets.all(AppConstants.paddingM),
              margin: const EdgeInsets.only(bottom: AppConstants.paddingM),
              decoration: BoxDecoration(
                color: AppConstants.errorColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(AppConstants.radiusM),
                border: Border.all(
                  color: AppConstants.errorColor.withValues(alpha: 0.3),
                ),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.error_outline,
                        color: AppConstants.errorColor,
                        size: AppConstants.iconM,
                      ),
                      const SizedBox(width: AppConstants.paddingS),
                      Expanded(
                        child: Text(
                          _errorMessage!,
                          style: AppConstants.bodyMedium.copyWith(
                            color: AppConstants.errorColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (!_permissionGranted) ...[
                    const SizedBox(height: AppConstants.paddingM),
                    TextButton(
                      onPressed: _openAppSettings,
                      child: const Text('Open Settings'),
                    ),
                  ],
                ],
              ),
            ),
          ],
          
          // Action buttons
          Column(
            children: [
              if (_permissionGranted) ...[
                // Permission already granted
                Container(
                  padding: const EdgeInsets.all(AppConstants.paddingM),
                  margin: const EdgeInsets.only(bottom: AppConstants.paddingM),
                  decoration: BoxDecoration(
                    color: AppConstants.successColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(AppConstants.radiusM),
                    border: Border.all(
                      color: AppConstants.successColor.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.check_circle,
                        color: AppConstants.successColor,
                        size: AppConstants.iconM,
                      ),
                      const SizedBox(width: AppConstants.paddingS),
                      Expanded(
                        child: Text(
                          'Location permission granted! You\'re all set.',
                          style: AppConstants.bodyMedium.copyWith(
                            color: AppConstants.successColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: widget.onNext,
                    child: const Text('Get Started'),
                  ),
                ),
              ] else ...[
                // Request permission
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton.icon(
                    onPressed: _isRequesting ? null : _requestLocationPermission,
                    icon: _isRequesting
                        ? const LoadingSpinner(size: 20, color: Colors.white)
                        : const Icon(Icons.location_on, size: 20),
                    label: Text(_isRequesting ? 'Requesting...' : 'Enable Location'),
                  ),
                ),
                
                const SizedBox(height: AppConstants.paddingM),
                
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: OutlinedButton(
                    onPressed: _isRequesting ? null : _skipForNow,
                    child: const Text('Skip for Now'),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBenefit(IconData icon, String title, String description) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: AppConstants.primaryPurple.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(AppConstants.radiusM),
          ),
          child: Icon(
            icon,
            color: AppConstants.primaryPurple,
            size: AppConstants.iconM,
          ),
        ),
        
        const SizedBox(width: AppConstants.paddingM),
        
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppConstants.label.copyWith(
                  color: AppConstants.primaryTextColor,
                ),
              ),
              
              const SizedBox(height: 2),
              
              Text(
                description,
                style: AppConstants.bodySmall.copyWith(
                  color: AppConstants.secondaryTextColor,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}