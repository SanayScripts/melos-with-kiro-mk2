import 'package:flutter/material.dart';
import '../../services/spotify_service.dart';
import '../../utils/constants.dart';
import '../../widgets/loading_widgets.dart';

/// First onboarding step: Connect Spotify account
class SpotifyConnectionScreen extends StatefulWidget {
  final VoidCallback onNext;
  final VoidCallback onSkip;

  const SpotifyConnectionScreen({
    super.key,
    required this.onNext,
    required this.onSkip,
  });

  @override
  State<SpotifyConnectionScreen> createState() => _SpotifyConnectionScreenState();
}

class _SpotifyConnectionScreenState extends State<SpotifyConnectionScreen> {
  final _spotifyService = SpotifyService();
  bool _isConnecting = false;
  String? _errorMessage;

  Future<void> _connectSpotify() async {
    setState(() {
      _isConnecting = true;
      _errorMessage = null;
    });

    try {
      // Check if we're in demo mode (no real Spotify credentials)
      if (AppConstants.spotifyClientId == 'demo_spotify_client_id') {
        // Demo mode - simulate successful connection
        await Future.delayed(const Duration(seconds: 2));
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Spotify connected successfully! (Demo Mode)'),
              backgroundColor: AppConstants.successColor,
            ),
          );
          
          await Future.delayed(const Duration(milliseconds: 500));
          widget.onNext();
        }
      } else {
        // Real Spotify integration
        final authUrl = await _spotifyService.initiateOAuth();
        // TODO: Launch web auth with the authUrl
        // For now, just proceed to next step
        widget.onNext();
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Failed to connect to Spotify. Please try again.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isConnecting = false;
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
          // Spotify logo and illustration
          Expanded(
            flex: 2,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Spotify-style icon
                Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    color: const Color(0xFF1DB954), // Spotify green
                    borderRadius: BorderRadius.circular(AppConstants.radiusXL),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF1DB954).withValues(alpha: 0.3),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.music_note,
                    size: 60,
                    color: Colors.white,
                  ),
                ),
                
                const SizedBox(height: AppConstants.paddingXL),
                
                Text(
                  'Connect Your Music',
                  style: AppConstants.headingMedium.copyWith(
                    color: AppConstants.primaryTextColor,
                  ),
                  textAlign: TextAlign.center,
                ),
                
                const SizedBox(height: AppConstants.paddingM),
                
                Text(
                  'Connect your Spotify account to show your music taste and find people with similar preferences.',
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
                  Icons.people_outline,
                  'Find Music Matches',
                  'Discover people with similar music taste',
                ),
                
                const SizedBox(height: AppConstants.paddingM),
                
                _buildBenefit(
                  Icons.library_music_outlined,
                  'Show Your Taste',
                  'Display your top artists and recent tracks',
                ),
                
                const SizedBox(height: AppConstants.paddingM),
                
                _buildBenefit(
                  Icons.refresh_outlined,
                  'Stay Updated',
                  'Automatically sync your latest music activity',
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
          ],
          
          // Action buttons
          Column(
            children: [
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: _isConnecting ? null : _connectSpotify,
                  icon: _isConnecting
                      ? const LoadingSpinner(size: 20, color: Colors.white)
                      : const Icon(Icons.music_note, size: 20),
                  label: Text(_isConnecting ? 'Connecting...' : 'Connect Spotify'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1DB954),
                  ),
                ),
              ),
              
              const SizedBox(height: AppConstants.paddingM),
              
              SizedBox(
                width: double.infinity,
                height: 50,
                child: OutlinedButton(
                  onPressed: _isConnecting ? null : widget.onSkip,
                  child: const Text('Skip for Now'),
                ),
              ),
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