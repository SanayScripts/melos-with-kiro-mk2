import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/database_service.dart';
import '../utils/constants.dart';
import '../widgets/loading_widgets.dart';

/// Screen for changing user's music genre preferences
class GenreSelectionScreen extends StatefulWidget {
  final UserModel currentUser;

  const GenreSelectionScreen({
    super.key,
    required this.currentUser,
  });

  @override
  State<GenreSelectionScreen> createState() => _GenreSelectionScreenState();
}

class _GenreSelectionScreenState extends State<GenreSelectionScreen> {
  final DatabaseService _databaseService = DatabaseService();
  List<String> _selectedGenres = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _selectedGenres = List.from(widget.currentUser.genres);
  }

  Future<void> _saveGenres() async {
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

      // Create updated user model with new genres
      final updatedUser = widget.currentUser.copyWith(
        genres: _selectedGenres,
        lastActive: DateTime.now(),
      );

      // Update in database
      await _databaseService.updateUser(updatedUser);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Music genres updated successfully'),
            backgroundColor: AppConstants.successColor,
          ),
        );
        Navigator.of(context).pop(updatedUser);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to update genres: $e'),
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
        title: const Text('Change Genres'),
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
              onPressed: _saveGenres,
              child: const Text('Save'),
            ),
        ],
      ),
      body: _isLoading
          ? const LoadingScreen()
          : SingleChildScrollView(
              padding: const EdgeInsets.all(AppConstants.paddingM),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(),
                  const SizedBox(height: AppConstants.paddingL),
                  _buildGenreSelection(),
                  const SizedBox(height: AppConstants.paddingL),
                  _buildWarningNote(),
                ],
              ),
            ),
    );
  }

  /// Builds the header section with instructions
  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Select Your Music Genres',
              style: AppConstants.headingMedium,
            ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppConstants.paddingS,
                vertical: AppConstants.paddingXS,
              ),
              decoration: BoxDecoration(
                color: _selectedGenres.length == 3
                    ? AppConstants.successColor.withOpacity(0.1)
                    : AppConstants.warningColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(AppConstants.radiusS),
                border: Border.all(
                  color: _selectedGenres.length == 3
                      ? AppConstants.successColor.withOpacity(0.3)
                      : AppConstants.warningColor.withOpacity(0.3),
                ),
              ),
              child: Text(
                '${_selectedGenres.length}/3',
                style: AppConstants.bodySmall.copyWith(
                  color: _selectedGenres.length == 3
                      ? AppConstants.successColor
                      : AppConstants.warningColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppConstants.paddingS),
        Text(
          'Choose exactly 3 genres that best represent your music taste. This will affect your match percentage with other users.',
          style: AppConstants.bodyMedium.copyWith(
            color: AppConstants.secondaryTextColor,
          ),
        ),
      ],
    );
  }

  /// Builds the genre selection chips
  Widget _buildGenreSelection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Available Genres',
          style: AppConstants.headingSmall,
        ),
        const SizedBox(height: AppConstants.paddingM),
        
        Wrap(
          spacing: AppConstants.paddingS,
          runSpacing: AppConstants.paddingS,
          children: AppConstants.musicGenres.map((genre) {
            final isSelected = _selectedGenres.contains(genre);
            final canSelect = _selectedGenres.length < 3 || isSelected;
            
            return FilterChip(
              label: Text(genre),
              selected: isSelected,
              onSelected: canSelect ? (selected) {
                setState(() {
                  if (selected) {
                    if (_selectedGenres.length < 3) {
                      _selectedGenres.add(genre);
                    }
                  } else {
                    _selectedGenres.remove(genre);
                  }
                });
              } : null,
              selectedColor: AppConstants.primaryPurple.withOpacity(0.2),
              checkmarkColor: AppConstants.primaryPurple,
              labelStyle: TextStyle(
                color: !canSelect
                    ? AppConstants.lightTextColor
                    : isSelected
                        ? AppConstants.primaryPurple
                        : AppConstants.primaryTextColor,
                fontWeight: isSelected ? FontWeight.w500 : FontWeight.normal,
              ),
              backgroundColor: !canSelect
                  ? AppConstants.surfaceColor.withOpacity(0.5)
                  : null,
            );
          }).toList(),
        ),
      ],
    );
  }

  /// Builds the warning note about match recalculation
  Widget _buildWarningNote() {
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
                'Important Note',
                style: AppConstants.bodyLarge.copyWith(
                  color: AppConstants.primaryPurple,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppConstants.paddingS),
          Text(
            'Changing your music genres will affect your compatibility with other users. Your match percentages will be recalculated based on your new genre preferences.',
            style: AppConstants.bodyMedium.copyWith(
              color: AppConstants.primaryTextColor,
            ),
          ),
        ],
      ),
    );
  }
}