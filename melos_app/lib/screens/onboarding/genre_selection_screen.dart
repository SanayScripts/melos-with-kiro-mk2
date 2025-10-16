import 'package:flutter/material.dart';
import '../../utils/constants.dart';

/// Third onboarding step: Select exactly 3 music genres
class GenreSelectionScreen extends StatefulWidget {
  final VoidCallback onNext;

  const GenreSelectionScreen({
    super.key,
    required this.onNext,
  });

  @override
  State<GenreSelectionScreen> createState() => _GenreSelectionScreenState();
}

class _GenreSelectionScreenState extends State<GenreSelectionScreen> {
  final Set<String> _selectedGenres = <String>{};
  String? _errorMessage;

  void _toggleGenre(String genre) {
    setState(() {
      if (_selectedGenres.contains(genre)) {
        _selectedGenres.remove(genre);
      } else if (_selectedGenres.length < 3) {
        _selectedGenres.add(genre);
      }
      _errorMessage = null;
    });
  }

  void _continue() {
    if (_selectedGenres.length != 3) {
      setState(() {
        _errorMessage = 'Please select exactly 3 genres';
      });
      return;
    }

    // Save selected genres and continue
    widget.onNext();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppConstants.paddingL),
      child: Column(
        children: [
          // Description
          Text(
            'Choose exactly 3 genres that best represent your music taste. This helps us find your perfect matches.',
            style: AppConstants.bodyMedium.copyWith(
              color: AppConstants.secondaryTextColor,
            ),
            textAlign: TextAlign.center,
          ),
          
          const SizedBox(height: AppConstants.paddingM),
          
          // Selection counter
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppConstants.paddingM,
              vertical: AppConstants.paddingS,
            ),
            decoration: BoxDecoration(
              color: _selectedGenres.length == 3 
                  ? AppConstants.successColor.withValues(alpha: 0.1)
                  : AppConstants.primaryPurple.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(AppConstants.radiusM),
              border: Border.all(
                color: _selectedGenres.length == 3 
                    ? AppConstants.successColor.withValues(alpha: 0.3)
                    : AppConstants.primaryPurple.withValues(alpha: 0.3),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  _selectedGenres.length == 3 ? Icons.check_circle : Icons.music_note,
                  color: _selectedGenres.length == 3 
                      ? AppConstants.successColor
                      : AppConstants.primaryPurple,
                  size: AppConstants.iconM,
                ),
                const SizedBox(width: AppConstants.paddingS),
                Text(
                  '${_selectedGenres.length}/3 genres selected',
                  style: AppConstants.label.copyWith(
                    color: _selectedGenres.length == 3 
                        ? AppConstants.successColor
                        : AppConstants.primaryPurple,
                  ),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: AppConstants.paddingL),
          
          // Error message
          if (_errorMessage != null) ...[
            Container(
              padding: const EdgeInsets.all(AppConstants.paddingM),
              decoration: BoxDecoration(
                color: AppConstants.errorColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(AppConstants.radiusM),
                border: Border.all(
                  color: AppConstants.errorColor.withValues(alpha: 0.3),
                ),
              ),
              child: Row(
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
            ),
            const SizedBox(height: AppConstants.paddingL),
          ],
          
          // Genre grid
          Expanded(
            child: GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 3,
                crossAxisSpacing: AppConstants.paddingM,
                mainAxisSpacing: AppConstants.paddingM,
              ),
              itemCount: AppConstants.musicGenres.length,
              itemBuilder: (context, index) {
                final genre = AppConstants.musicGenres[index];
                final isSelected = _selectedGenres.contains(genre);
                final canSelect = _selectedGenres.length < 3 || isSelected;
                
                return GestureDetector(
                  onTap: canSelect ? () => _toggleGenre(genre) : null,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    decoration: BoxDecoration(
                      color: isSelected 
                          ? AppConstants.primaryPurple
                          : canSelect 
                              ? AppConstants.cardBackground
                              : AppConstants.surfaceColor,
                      borderRadius: BorderRadius.circular(AppConstants.radiusM),
                      border: Border.all(
                        color: isSelected 
                            ? AppConstants.primaryPurple
                            : canSelect 
                                ? AppConstants.borderColor
                                : AppConstants.lightTextColor,
                        width: isSelected ? 2 : 1,
                      ),
                      boxShadow: isSelected 
                          ? [
                              BoxShadow(
                                color: AppConstants.primaryPurple.withValues(alpha: 0.3),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ]
                          : null,
                    ),
                    child: Center(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (isSelected) ...[
                            const Icon(
                              Icons.check,
                              color: Colors.white,
                              size: 18,
                            ),
                            const SizedBox(width: AppConstants.paddingS),
                          ],
                          Flexible(
                            child: Text(
                              genre,
                              style: AppConstants.label.copyWith(
                                color: isSelected 
                                    ? Colors.white
                                    : canSelect 
                                        ? AppConstants.primaryTextColor
                                        : AppConstants.lightTextColor,
                                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                              ),
                              textAlign: TextAlign.center,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          
          const SizedBox(height: AppConstants.paddingL),
          
          // Continue button
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: _continue,
              child: const Text('Continue'),
            ),
          ),
        ],
      ),
    );
  }
}