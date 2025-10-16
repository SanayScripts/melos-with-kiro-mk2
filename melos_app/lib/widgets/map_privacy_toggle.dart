import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/map_provider.dart';
import '../utils/constants.dart';

/// Widget for toggling map visibility privacy setting
class MapPrivacyToggle extends StatefulWidget {
  final bool initialValue;
  final ValueChanged<bool>? onChanged;

  const MapPrivacyToggle({
    super.key,
    required this.initialValue,
    this.onChanged,
  });

  @override
  State<MapPrivacyToggle> createState() => _MapPrivacyToggleState();
}

class _MapPrivacyToggleState extends State<MapPrivacyToggle> {
  late bool _isVisible;
  bool _isUpdating = false;

  @override
  void initState() {
    super.initState();
    _isVisible = widget.initialValue;
  }

  Future<void> _toggleVisibility(bool value) async {
    if (_isUpdating) return;

    setState(() {
      _isUpdating = true;
    });

    try {
      final authProvider = context.read<AuthProvider>();
      final mapProvider = context.read<MapProvider>();
      final currentUser = authProvider.currentUser;

      if (currentUser != null) {
        await mapProvider.updateMapVisibility(currentUser.uid, value);
        
        setState(() {
          _isVisible = value;
        });

        widget.onChanged?.call(value);

        // Show feedback to user
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                value 
                    ? 'You are now visible on the map'
                    : 'You are now hidden from the map',
              ),
              backgroundColor: AppConstants.successColor,
              duration: const Duration(seconds: 2),
            ),
          );
        }
      }
    } catch (e) {
      // Revert the toggle if update failed
      setState(() {
        _isVisible = !value;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to update map visibility: $e'),
            backgroundColor: AppConstants.errorColor,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isUpdating = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppConstants.paddingM),
      decoration: BoxDecoration(
        color: AppConstants.cardBackground,
        borderRadius: BorderRadius.circular(AppConstants.radiusM),
        border: Border.all(
          color: AppConstants.borderColor,
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                _isVisible ? Icons.visibility : Icons.visibility_off,
                color: _isVisible 
                    ? AppConstants.primaryPurple 
                    : AppConstants.secondaryTextColor,
                size: AppConstants.iconM,
              ),
              const SizedBox(width: AppConstants.paddingM),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Show on Map',
                      style: AppConstants.label,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _isVisible 
                          ? 'Other users can see you on the map'
                          : 'You are hidden from the map',
                      style: AppConstants.caption,
                    ),
                  ],
                ),
              ),
              if (_isUpdating)
                const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                  ),
                )
              else
                Switch(
                  value: _isVisible,
                  onChanged: _toggleVisibility,
                  activeColor: AppConstants.primaryPurple,
                  activeTrackColor: AppConstants.primaryPurple.withOpacity(0.3),
                ),
            ],
          ),
          const SizedBox(height: AppConstants.paddingS),
          Container(
            padding: const EdgeInsets.all(AppConstants.paddingS),
            decoration: BoxDecoration(
              color: AppConstants.surfaceColor,
              borderRadius: BorderRadius.circular(AppConstants.radiusS),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.info_outline,
                  size: AppConstants.iconS,
                  color: AppConstants.secondaryTextColor,
                ),
                const SizedBox(width: AppConstants.paddingS),
                Expanded(
                  child: Text(
                    'Your exact location is never shared. Only your city is visible to others.',
                    style: AppConstants.caption,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}