import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/user_model.dart';
import '../providers/user_provider.dart';
import '../services/database_service.dart';
import '../services/location_service.dart';
import '../utils/constants.dart';
import '../utils/validation_utils.dart';
import '../utils/helpers.dart';
import '../widgets/loading_widgets.dart';

/// Screen for editing user profile information
class EditProfileScreen extends StatefulWidget {
  final UserModel user;

  const EditProfileScreen({
    super.key,
    required this.user,
  });

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _bioController = TextEditingController();
  final _cityController = TextEditingController();
  
  final DatabaseService _databaseService = DatabaseService();
  final LocationService _locationService = LocationService();
  final ImagePicker _imagePicker = ImagePicker();
  
  List<String> _selectedGenres = [];
  File? _selectedImage;
  String? _profileImageUrl;
  bool _isLoading = false;
  bool _isUploadingImage = false;

  @override
  void initState() {
    super.initState();
    _initializeForm();
  }

  void _initializeForm() {
    _nameController.text = widget.user.displayName;
    _bioController.text = widget.user.bio;
    _cityController.text = widget.user.city;
    _selectedGenres = List.from(widget.user.genres);
    _profileImageUrl = widget.user.profilePhotoUrl;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _bioController.dispose();
    _cityController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: AppConstants.maxImageWidth.toDouble(),
        maxHeight: AppConstants.maxImageHeight.toDouble(),
        imageQuality: AppConstants.imageQuality,
      );

      if (image != null) {
        setState(() {
          _selectedImage = File(image.path);
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to pick image: $e'),
            backgroundColor: AppConstants.errorColor,
          ),
        );
      }
    }
  }

  Future<String?> _uploadImage() async {
    if (_selectedImage == null) return _profileImageUrl;

    try {
      setState(() {
        _isUploadingImage = true;
      });

      final fileName = 'profile_${widget.user.id}_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final storageRef = FirebaseStorage.instance.ref().child('profile_images/$fileName');
      
      final uploadTask = storageRef.putFile(_selectedImage!);
      final snapshot = await uploadTask;
      final downloadUrl = await snapshot.ref.getDownloadURL();
      
      return downloadUrl;
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to upload image: $e'),
            backgroundColor: AppConstants.errorColor,
          ),
        );
      }
      return _profileImageUrl;
    } finally {
      setState(() {
        _isUploadingImage = false;
      });
    }
  }

  Future<void> _updateLocation() async {
    try {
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
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to get current location: $e'),
            backgroundColor: AppConstants.errorColor,
          ),
        );
      }
    }
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedGenres.length != 3) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(AppConstants.errorGenreSelection),
          backgroundColor: AppConstants.errorColor,
        ),
      );
      return;
    }

    try {
      setState(() {
        _isLoading = true;
      });

      // Upload image if selected
      final imageUrl = await _uploadImage();
      
      // Get coordinates for the city if changed
      double latitude = widget.user.latitude;
      double longitude = widget.user.longitude;
      
      if (_cityController.text.trim() != widget.user.city) {
        try {
          final position = await _locationService.getCurrentPosition();
          if (position != null) {
            latitude = position.latitude;
            longitude = position.longitude;
          }
        } catch (e) {
          // Use existing coordinates if location fetch fails
        }
      }

      // Create updated user model
      final updatedUser = widget.user.copyWith(
        displayName: _nameController.text.trim(),
        bio: _bioController.text.trim(),
        city: _cityController.text.trim(),
        genres: _selectedGenres,
        profilePhotoUrl: imageUrl,
        latitude: latitude,
        longitude: longitude,
        lastActive: DateTime.now(),
      );

      // Update in database
      await _databaseService.updateUser(updatedUser);

      // Update user provider
      final userProvider = Provider.of<UserProvider>(context, listen: false);
      userProvider.setCurrentUser(updatedUser);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(AppConstants.successProfileUpdated),
            backgroundColor: AppConstants.successColor,
          ),
        );
        Navigator.of(context).pop(updatedUser);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to update profile: $e'),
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
        title: const Text('Edit Profile'),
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
              onPressed: _saveProfile,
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
                    _buildProfileImageSection(),
                    const SizedBox(height: AppConstants.paddingL),
                    _buildBasicInfoSection(),
                    const SizedBox(height: AppConstants.paddingL),
                    _buildGenreSelectionSection(),
                    const SizedBox(height: AppConstants.paddingXL),
                  ],
                ),
              ),
            ),
    );
  } 
 /// Builds the profile image section with upload functionality
  Widget _buildProfileImageSection() {
    return Center(
      child: Column(
        children: [
          Stack(
            children: [
              Container(
                width: AppConstants.profileImageXL,
                height: AppConstants.profileImageXL,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppConstants.primaryPurple.withOpacity(0.3),
                    width: 3,
                  ),
                ),
                child: ClipOval(
                  child: _selectedImage != null
                      ? Image.file(
                          _selectedImage!,
                          fit: BoxFit.cover,
                        )
                      : CachedNetworkImage(
                          imageUrl: _profileImageUrl ?? '',
                          fit: BoxFit.cover,
                          placeholder: (context, url) => Container(
                            color: AppConstants.surfaceColor,
                            child: const Icon(
                              Icons.person,
                              size: AppConstants.iconXL,
                              color: AppConstants.lightTextColor,
                            ),
                          ),
                          errorWidget: (context, url, error) => Container(
                            color: AppConstants.surfaceColor,
                            child: const Icon(
                              Icons.person,
                              size: AppConstants.iconXL,
                              color: AppConstants.lightTextColor,
                            ),
                          ),
                        ),
                ),
              ),
              
              // Upload button overlay
              Positioned(
                bottom: 0,
                right: 0,
                child: Container(
                  decoration: BoxDecoration(
                    color: AppConstants.primaryPurple,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white,
                      width: 2,
                    ),
                  ),
                  child: IconButton(
                    onPressed: _isUploadingImage ? null : _pickImage,
                    icon: _isUploadingImage
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(
                            Icons.camera_alt,
                            color: Colors.white,
                            size: AppConstants.iconM,
                          ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppConstants.paddingS),
          Text(
            'Tap to change photo',
            style: AppConstants.caption,
          ),
        ],
      ),
    );
  }

  /// Builds the basic information form section
  Widget _buildBasicInfoSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Basic Information',
          style: AppConstants.headingSmall,
        ),
        const SizedBox(height: AppConstants.paddingM),
        
        // Name field
        TextFormField(
          controller: _nameController,
          decoration: const InputDecoration(
            labelText: 'Display Name',
            hintText: 'Enter your display name',
            prefixIcon: Icon(Icons.person_outline),
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return AppConstants.errorRequiredField;
            }
            if (value.trim().length > 50) {
              return 'Name must be 50 characters or less';
            }
            return null;
          },
          textCapitalization: TextCapitalization.words,
        ),
        const SizedBox(height: AppConstants.paddingM),
        
        // Bio field
        TextFormField(
          controller: _bioController,
          decoration: const InputDecoration(
            labelText: 'Bio',
            hintText: 'Tell others about yourself...',
            prefixIcon: Icon(Icons.edit_outlined),
          ),
          maxLines: 3,
          maxLength: AppConstants.maxBioLength,
          validator: (value) {
            if (value != null && value.length > AppConstants.maxBioLength) {
              return 'Bio must be ${AppConstants.maxBioLength} characters or less';
            }
            return null;
          },
          textCapitalization: TextCapitalization.sentences,
        ),
        const SizedBox(height: AppConstants.paddingM),
        
        // City field
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: _cityController,
                decoration: const InputDecoration(
                  labelText: 'City',
                  hintText: 'Enter your city',
                  prefixIcon: Icon(Icons.location_on_outlined),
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
              ),
            ),
            const SizedBox(width: AppConstants.paddingS),
            IconButton(
              onPressed: _updateLocation,
              icon: const Icon(Icons.my_location),
              tooltip: 'Use current location',
            ),
          ],
        ),
      ],
    );
  }

  /// Builds the genre selection section
  Widget _buildGenreSelectionSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Music Genres',
              style: AppConstants.headingSmall,
            ),
            const Spacer(),
            Text(
              '${_selectedGenres.length}/3',
              style: AppConstants.caption.copyWith(
                color: _selectedGenres.length == 3
                    ? AppConstants.successColor
                    : AppConstants.secondaryTextColor,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppConstants.paddingS),
        Text(
          'Select exactly 3 genres that best represent your music taste',
          style: AppConstants.caption,
        ),
        const SizedBox(height: AppConstants.paddingM),
        
        // Genre chips
        Wrap(
          spacing: AppConstants.paddingS,
          runSpacing: AppConstants.paddingS,
          children: AppConstants.musicGenres.map((genre) {
            final isSelected = _selectedGenres.contains(genre);
            return FilterChip(
              label: Text(genre),
              selected: isSelected,
              onSelected: (selected) {
                setState(() {
                  if (selected) {
                    if (_selectedGenres.length < 3) {
                      _selectedGenres.add(genre);
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('You can only select 3 genres'),
                          duration: Duration(seconds: 2),
                        ),
                      );
                    }
                  } else {
                    _selectedGenres.remove(genre);
                  }
                });
              },
              selectedColor: AppConstants.primaryPurple.withOpacity(0.2),
              checkmarkColor: AppConstants.primaryPurple,
              labelStyle: TextStyle(
                color: isSelected
                    ? AppConstants.primaryPurple
                    : AppConstants.primaryTextColor,
                fontWeight: isSelected ? FontWeight.w500 : FontWeight.normal,
              ),
            );
          }).toList(),
        ),
        
        if (_selectedGenres.length != 3) ...[
          const SizedBox(height: AppConstants.paddingM),
          Container(
            padding: const EdgeInsets.all(AppConstants.paddingS),
            decoration: BoxDecoration(
              color: AppConstants.warningColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(AppConstants.radiusS),
              border: Border.all(
                color: AppConstants.warningColor.withOpacity(0.3),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.warning_outlined,
                  color: AppConstants.warningColor,
                  size: AppConstants.iconS,
                ),
                const SizedBox(width: AppConstants.paddingS),
                Expanded(
                  child: Text(
                    'Please select exactly 3 genres to continue',
                    style: AppConstants.bodySmall.copyWith(
                      color: AppConstants.warningColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}