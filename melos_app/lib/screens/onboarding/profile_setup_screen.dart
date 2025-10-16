import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../../utils/constants.dart';
import '../../utils/validation_utils.dart';
import '../../widgets/loading_widgets.dart';

/// Second onboarding step: Set up user profile
class ProfileSetupScreen extends StatefulWidget {
  final VoidCallback onNext;

  const ProfileSetupScreen({
    super.key,
    required this.onNext,
  });

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _bioController = TextEditingController();
  final _cityController = TextEditingController();
  final _imagePicker = ImagePicker();
  
  File? _selectedImage;
  bool _isLoading = false;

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
          const SnackBar(
            content: Text('Failed to pick image. Please try again.'),
            backgroundColor: AppConstants.errorColor,
          ),
        );
      }
    }
  }

  Future<void> _takePhoto() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.camera,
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
          const SnackBar(
            content: Text('Failed to take photo. Please try again.'),
            backgroundColor: AppConstants.errorColor,
          ),
        );
      }
    }
  }

  void _showImagePickerOptions() {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Choose from Gallery'),
              onTap: () {
                Navigator.of(context).pop();
                _pickImage();
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Take Photo'),
              onTap: () {
                Navigator.of(context).pop();
                _takePhoto();
              },
            ),
            if (_selectedImage != null)
              ListTile(
                leading: const Icon(Icons.delete),
                title: const Text('Remove Photo'),
                onTap: () {
                  Navigator.of(context).pop();
                  setState(() {
                    _selectedImage = null;
                  });
                },
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      // Simulate saving profile data
      await Future.delayed(const Duration(seconds: 1));
      
      if (mounted) {
        widget.onNext();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to save profile. Please try again.'),
            backgroundColor: AppConstants.errorColor,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppConstants.paddingL),
      child: Column(
        children: [
          // Description
          Text(
            'Tell us about yourself so others can get to know you better.',
            style: AppConstants.bodyMedium.copyWith(
              color: AppConstants.secondaryTextColor,
            ),
            textAlign: TextAlign.center,
          ),
          
          const SizedBox(height: AppConstants.paddingXL),
          
          // Profile form
          Expanded(
            child: Form(
              key: _formKey,
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    // Profile photo picker
                    _buildProfilePhotoPicker(),
                    
                    const SizedBox(height: AppConstants.paddingXL),
                    
                    // Name field
                    TextFormField(
                      controller: _nameController,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Display Name',
                        hintText: 'How should others see your name?',
                        prefixIcon: Icon(Icons.person_outline),
                      ),
                      validator: (value) => ValidationUtils.getDisplayNameError(value),
                    ),
                    
                    const SizedBox(height: AppConstants.paddingM),
                    
                    // City field
                    TextFormField(
                      controller: _cityController,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'City',
                        hintText: 'Where are you located?',
                        prefixIcon: Icon(Icons.location_on_outlined),
                      ),
                      validator: (value) => ValidationUtils.getCityError(value),
                    ),
                    
                    const SizedBox(height: AppConstants.paddingM),
                    
                    // Bio field
                    TextFormField(
                      controller: _bioController,
                      maxLines: 4,
                      maxLength: AppConstants.maxBioLength,
                      textInputAction: TextInputAction.done,
                      decoration: const InputDecoration(
                        labelText: 'Bio (Optional)',
                        hintText: 'Tell others about your music journey, favorite artists, or anything else you\'d like to share...',
                        prefixIcon: Icon(Icons.edit_outlined),
                        alignLabelWithHint: true,
                      ),
                      validator: (value) => ValidationUtils.getBioError(value),
                    ),
                  ],
                ),
              ),
            ),
          ),
          
          // Continue button
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: _isLoading ? null : _saveProfile,
              child: _isLoading
                  ? const LoadingSpinner(size: 20, color: Colors.white)
                  : const Text('Continue'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfilePhotoPicker() {
    return Column(
      children: [
        // Photo preview
        GestureDetector(
          onTap: _showImagePickerOptions,
          child: Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              color: AppConstants.surfaceColor,
              shape: BoxShape.circle,
              border: Border.all(
                color: AppConstants.borderColor,
                width: 2,
              ),
            ),
            child: _selectedImage != null
                ? ClipOval(
                    child: Image.file(
                      _selectedImage!,
                      width: 120,
                      height: 120,
                      fit: BoxFit.cover,
                    ),
                  )
                : const Icon(
                    Icons.add_a_photo,
                    size: 40,
                    color: AppConstants.lightTextColor,
                  ),
          ),
        ),
        
        const SizedBox(height: AppConstants.paddingM),
        
        // Photo picker button
        TextButton.icon(
          onPressed: _showImagePickerOptions,
          icon: const Icon(Icons.camera_alt),
          label: Text(_selectedImage != null ? 'Change Photo' : 'Add Photo'),
        ),
        
        const SizedBox(height: AppConstants.paddingS),
        
        Text(
          'Add a photo to help others recognize you',
          style: AppConstants.bodySmall.copyWith(
            color: AppConstants.lightTextColor,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}