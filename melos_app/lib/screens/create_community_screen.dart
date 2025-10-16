import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/community_provider.dart';
import '../providers/auth_provider.dart';
import '../models/community_model.dart';
import '../utils/constants.dart';
import '../utils/validation_utils.dart';

/// Screen for creating a new community with validation
class CreateCommunityScreen extends StatefulWidget {
  const CreateCommunityScreen({super.key});

  @override
  State<CreateCommunityScreen> createState() => _CreateCommunityScreenState();
}

class _CreateCommunityScreenState extends State<CreateCommunityScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _cityController = TextEditingController();
  
  final List<String> _selectedGenres = [];
  bool _isLoading = false;

  // Available music genres (same as in genre selection screen)
  final List<String> _availableGenres = [
    'Rock', 'Pop', 'Hip Hop', 'Jazz', 'Classical', 'Electronic', 'Country',
    'R&B', 'Reggae', 'Blues', 'Folk', 'Punk', 'Metal', 'Indie', 'Alternative',
    'Funk', 'Soul', 'Gospel', 'Latin', 'World', 'Ambient', 'House', 'Techno',
    'Dubstep', 'Trap', 'Lo-fi', 'Acoustic', 'Singer-Songwriter'
  ];

  @override
  void initState() {
    super.initState();
    _initializeUserCity();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _cityController.dispose();
    super.dispose();
  }

  /// Initialize city field with current user's city
  void _initializeUserCity() {
    final currentUser = context.read<AuthProvider>().currentUser;
    if (currentUser != null) {
      // TODO: Get city from UserModel when available
      _cityController.text = '';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppConstants.backgroundColor,
      appBar: _buildAppBar(),
      body: _buildBody(),
    );
  }

  /// Build the app bar
  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: const Text('Create Community'),
      backgroundColor: AppConstants.backgroundColor,
      elevation: 0,
      actions: [
        TextButton(
          onPressed: _isLoading ? null : _handleCreateCommunity,
          child: _isLoading
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Create'),
        ),
      ],
    );
  }

  /// Build the main body
  Widget _buildBody() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppConstants.paddingM),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildNameField(),
            const SizedBox(height: AppConstants.paddingM),
            _buildDescriptionField(),
            const SizedBox(height: AppConstants.paddingM),
            _buildCityField(),
            const SizedBox(height: AppConstants.paddingM),
            _buildGenreSelection(),
            const SizedBox(height: AppConstants.paddingXL),
            _buildCreateButton(),
          ],
        ),
      ),
    );
  }

  /// Build community name field
  Widget _buildNameField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Community Name',
          style: AppConstants.label,
        ),
        const SizedBox(height: AppConstants.paddingS),
        TextFormField(
          controller: _nameController,
          decoration: const InputDecoration(
            hintText: 'Enter community name',
            border: OutlineInputBorder(),
          ),
          maxLength: 50,
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Community name is required';
            }
            if (value.trim().length < 3) {
              return 'Community name must be at least 3 characters';
            }
            return null;
          },
        ),
      ],
    );
  }

  /// Build description field
  Widget _buildDescriptionField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Description',
          style: AppConstants.label,
        ),
        const SizedBox(height: AppConstants.paddingS),
        TextFormField(
          controller: _descriptionController,
          decoration: const InputDecoration(
            hintText: 'Describe your community...',
            border: OutlineInputBorder(),
          ),
          maxLines: 4,
          maxLength: 300,
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Description is required';
            }
            if (value.trim().length < 10) {
              return 'Description must be at least 10 characters';
            }
            return null;
          },
        ),
      ],
    );
  }

  /// Build city field
  Widget _buildCityField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'City',
          style: AppConstants.label,
        ),
        const SizedBox(height: AppConstants.paddingS),
        TextFormField(
          controller: _cityController,
          decoration: const InputDecoration(
            hintText: 'Enter city name',
            border: OutlineInputBorder(),
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'City is required';
            }
            return null;
          },
        ),
      ],
    );
  }

  /// Build genre selection section
  Widget _buildGenreSelection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text(
              'Genres',
              style: AppConstants.label,
            ),
            const SizedBox(width: AppConstants.paddingS),
            Text(
              '(Select exactly 2)',
              style: AppConstants.caption.copyWith(
                color: AppConstants.primaryPurple,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppConstants.paddingS),
        _buildGenreChips(),
        if (_selectedGenres.length != 2)
          Padding(
            padding: const EdgeInsets.only(top: AppConstants.paddingS),
            child: Text(
              'Please select exactly 2 genres',
              style: AppConstants.caption.copyWith(
                color: AppConstants.errorColor,
              ),
            ),
          ),
      ],
    );
  }

  /// Build genre selection chips
  Widget _buildGenreChips() {
    return Wrap(
      spacing: AppConstants.paddingS,
      runSpacing: AppConstants.paddingS,
      children: _availableGenres.map((genre) {
        final isSelected = _selectedGenres.contains(genre);
        return FilterChip(
          label: Text(genre),
          selected: isSelected,
          onSelected: (selected) => _handleGenreSelection(genre, selected),
          selectedColor: AppConstants.primaryPurple.withOpacity(0.2),
          checkmarkColor: AppConstants.primaryPurple,
        );
      }).toList(),
    );
  }

  /// Build create button
  Widget _buildCreateButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _isLoading ? null : _handleCreateCommunity,
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: AppConstants.paddingM),
        ),
        child: _isLoading
            ? const CircularProgressIndicator()
            : const Text('Create Community'),
      ),
    );
  }

  /// Handle genre selection
  void _handleGenreSelection(String genre, bool selected) {
    setState(() {
      if (selected) {
        if (_selectedGenres.length < 2) {
          _selectedGenres.add(genre);
        }
      } else {
        _selectedGenres.remove(genre);
      }
    });
  }

  /// Handle community creation
  void _handleCreateCommunity() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_selectedGenres.length != 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select exactly 2 genres'),
          backgroundColor: AppConstants.errorColor,
        ),
      );
      return;
    }

    final currentUser = context.read<AuthProvider>().currentUser;
    if (currentUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('You must be logged in to create a community'),
          backgroundColor: AppConstants.errorColor,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final community = CommunityModel(
        id: '', // Will be set by Firestore
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim(),
        genres: _selectedGenres,
        city: _cityController.text.trim(),
        creatorId: currentUser.uid,
        memberIds: [currentUser.uid], // Creator is automatically a member
        memberCount: 1,
        createdAt: DateTime.now(),
      );

      final communityProvider = context.read<CommunityProvider>();
      final success = await communityProvider.createCommunity(community);

      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Community created successfully!'),
            backgroundColor: AppConstants.successColor,
          ),
        );
        Navigator.of(context).pop();
      } else if (mounted && communityProvider.error != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(communityProvider.error!),
            backgroundColor: AppConstants.errorColor,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to create community: $e'),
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
}