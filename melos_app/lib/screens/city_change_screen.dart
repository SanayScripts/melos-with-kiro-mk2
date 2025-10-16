import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/database_service.dart';
import '../services/location_service.dart';
import '../utils/constants.dart';
import '../widgets/loading_widgets.dart';

/// Screen for changing user's city location
class CityChangeScreen extends StatefulWidget {
  final UserModel currentUser;

  const CityChangeScreen({
    super.key,
    required this.currentUser,
  });

  @override
  State<CityChangeScreen> createState() => _CityChangeScreenState();
}

class _CityChangeScreenState extends State<CityChangeScreen> {
  final _formKey = GlobalKey<FormState>();
  final _cityController = TextEditingController();
  final DatabaseService _databaseService = DatabaseService();
  final LocationService _locationService = LocationService();
  
  bool _isLoading = false;
  bool _isGettingLocation = false;

  @override
  void initState() {
    super.initState();
    _cityController.text = widget.currentUser.city;
  }

  @override
  void dispose() {
    _cityController.dispose();
    super.dispose();
  }

  Future<void> _getCurrentLocation() async {
    try {
      setState(() {
        _isGettingLocation = true;
      });

      final position = await _locationService.getCurrentPosition();
      if (position != null) {
        final city = await _locationService.getCityFromCoordinates(
          position.latitude,
          position.longitude,
        );
        
        setState(() {
          _cityController.text = city ?? '';
        });
      }
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Location updated successfully'),
            backgroundColor: AppConstants.successColor,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to get current location: $e'),
            backgroundColor: AppConstants.errorColor,
          ),
        );
      }
    } finally {
      setState(() {
        _isGettingLocation = false;
      });
    }
  }

  Future<void> _saveCity() async {
    if (!_formKey.currentState!.validate()) return;

    final newCity = _cityController.text.trim();
    if (newCity == widget.currentUser.city) {
      Navigator.of(context).pop();
      return;
    }

    try {
      setState(() {
        _isLoading = true;
      });

      // Get coordinates for the new city
      double latitude = widget.currentUser.latitude;
      double longitude = widget.currentUser.longitude;
      
      try {
        final position = await _locationService.getCurrentPosition();
        if (position != null) {
          latitude = position.latitude;
          longitude = position.longitude;
        }
      } catch (e) {
        // Use existing coordinates if location fetch fails
        // This is acceptable as the city name is the primary identifier
      }

      // Create updated user model
      final updatedUser = widget.currentUser.copyWith(
        city: newCity,
        latitude: latitude,
        longitude: longitude,
        lastActive: DateTime.now(),
      );

      // Update in database
      await _databaseService.updateUser(updatedUser);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('City updated successfully'),
            backgroundColor: AppConstants.successColor,
          ),
        );
        Navigator.of(context).pop(updatedUser);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to update city: $e'),
            backgroundColor: AppConstants.errorColor,
          ),
        );
      }
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Change City'),
        actions: [
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
          else
            TextButton(
              onPressed: _saveCity,
              child: const Text('Save'),
            ),
        ],
      ),
      body: _isLoading
          ? const LoadingScreen()
          : SingleChildScrollView(
              padding: const EdgeInsets.all(AppConstants.paddingM),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(),
                    const SizedBox(height: AppConstants.paddingL),
                    _buildCityInput(),
                    const SizedBox(height: AppConstants.paddingL),
                    _buildLocationButton(),
                    const SizedBox(height: AppConstants.paddingL),
                    _buildInfoNote(),
                  ],
                ),
              ),
            ),
    );
  }

  /// Builds the header section
  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Update Your City',
          style: AppConstants.headingMedium,
        ),
        const SizedBox(height: AppConstants.paddingS),
        Text(
          'Your city is used to find nearby music lovers and communities. Make sure it\'s accurate to get the best matches.',
          style: AppConstants.bodyMedium.copyWith(
            color: AppConstants.secondaryTextColor,
          ),
        ),
      ],
    );
  }

  /// Builds the city input field
  Widget _buildCityInput() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'City Name',
          style: AppConstants.headingSmall,
        ),
        const SizedBox(height: AppConstants.paddingM),
        
        TextFormField(
          controller: _cityController,
          decoration: const InputDecoration(
            labelText: 'Enter your city',
            hintText: 'e.g., New York, London, Tokyo',
            prefixIcon: Icon(Icons.location_city_outlined),
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return AppConstants.errorRequiredField;
            }
            if (value.trim().length > 100) {
              return 'City name must be 100 characters or less';
            }
            return null;
          },
          textCapitalization: TextCapitalization.words,
          onFieldSubmitted: (_) => _saveCity(),
        ),
      ],
    );
  }

  /// Builds the current location button
  Widget _buildLocationButton() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Options',
          style: AppConstants.headingSmall,
        ),
        const SizedBox(height: AppConstants.paddingM),
        
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: _isGettingLocation ? null : _getCurrentLocation,
            icon: _isGettingLocation
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.my_location),
            label: Text(
              _isGettingLocation 
                  ? 'Getting location...' 
                  : 'Use Current Location',
            ),
          ),
        ),
      ],
    );
  }

  /// Builds the information note
  Widget _buildInfoNote() {
    return Container(
      padding: const EdgeInsets.all(AppConstants.paddingM),
      decoration: BoxDecoration(
        color: AppConstants.primaryPurple.withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppConstants.radiusM),
        border: Border.all(
          color: AppConstants.primaryPurple.withOpacity(0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.info_outline,
                color: AppConstants.primaryPurple,
                size: AppConstants.iconM,
              ),
              const SizedBox(width: AppConstants.paddingS),
              Text(
                'What happens when you change your city?',
                style: AppConstants.bodyLarge.copyWith(
                  color: AppConstants.primaryPurple,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppConstants.paddingS),
          Text(
            '• Your feed will show users from your new city\n'
            '• You\'ll see different communities in your area\n'
            '• Your location on the map will be updated\n'
            '• Previous matches may no longer appear if they\'re too far away',
            style: AppConstants.bodyMedium.copyWith(
              color: AppConstants.primaryTextColor,
            ),
          ),
        ],
      ),
    );
  }
}