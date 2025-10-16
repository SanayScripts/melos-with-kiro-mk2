import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/user_model.dart';
import '../providers/auth_provider.dart';
import '../providers/user_provider.dart';
import '../services/spotify_service.dart';
import '../services/database_service.dart';
import '../utils/constants.dart';
import '../widgets/loading_widgets.dart';
import 'edit_profile_screen.dart';
import 'genre_selection_screen.dart';
import 'city_change_screen.dart';

/// Settings screen with profile management and account options
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final SpotifyService _spotifyService = SpotifyService();
  final DatabaseService _databaseService = DatabaseService();
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        centerTitle: true,
      ),
      body: Consumer2<UserProvider, AuthProvider>(
        builder: (context, userProvider, authProvider, child) {
          final user = userProvider.currentUser;
          
          if (user == null) {
            return const Center(
              child: Text('User data not available'),
            );
          }

          return _isLoading
              ? const LoadingScreen()
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(AppConstants.paddingM),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildProfileSection(user),
                      const SizedBox(height: AppConstants.paddingL),
                      _buildMusicSection(user),
                      const SizedBox(height: AppConstants.paddingL),
                      _buildPrivacySection(user),
                      const SizedBox(height: AppConstants.paddingL),
                      _buildAccountSection(authProvider),
                    ],
                  ),
                );
        },
      ),
    );
  }

  /// Builds the profile management section
  Widget _buildProfileSection(UserModel user) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Profile',
          style: AppConstants.headingSmall,
        ),
        const SizedBox(height: AppConstants.paddingM),
        
        _buildSettingsItem(
          icon: Icons.edit_outlined,
          title: 'Edit Profile',
          subtitle: 'Update your name, bio, and photo',
          onTap: () => _navigateToEditProfile(user),
        ),
        
        _buildSettingsItem(
          icon: Icons.music_note_outlined,
          title: 'Change Genres',
          subtitle: 'Update your music preferences (${user.genres.join(', ')})',
          onTap: () => _navigateToGenreSelection(user),
        ),
        
        _buildSettingsItem(
          icon: Icons.location_on_outlined,
          title: 'Change City',
          subtitle: 'Currently: ${user.city}',
          onTap: () => _navigateToCityChange(user),
        ),
      ],
    );
  }

  /// Builds the music integration section
  Widget _buildMusicSection(UserModel user) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Music Integration',
          style: AppConstants.headingSmall,
        ),
        const SizedBox(height: AppConstants.paddingM),
        
        _buildSettingsItem(
          icon: Icons.library_music_outlined,
          title: 'Spotify Connection',
          subtitle: user.spotifyConnected 
              ? 'Connected - Tap to reconnect'
              : 'Not connected - Tap to connect',
          trailing: Icon(
            user.spotifyConnected ? Icons.check_circle : Icons.error_outline,
            color: user.spotifyConnected 
                ? AppConstants.successColor 
                : AppConstants.warningColor,
          ),
          onTap: () => _handleSpotifyReconnection(),
        ),
      ],
    );
  }

  /// Builds the privacy settings section
  Widget _buildPrivacySection(UserModel user) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Privacy',
          style: AppConstants.headingSmall,
        ),
        const SizedBox(height: AppConstants.paddingM),
        
        _buildSettingsItem(
          icon: Icons.map_outlined,
          title: 'Map Visibility',
          subtitle: user.showOnMap 
              ? 'You appear on the map to other users'
              : 'You are hidden from the map',
          trailing: Switch(
            value: user.showOnMap,
            onChanged: (value) => _toggleMapVisibility(user, value),
            activeColor: AppConstants.primaryPurple,
          ),
          onTap: () => _toggleMapVisibility(user, !user.showOnMap),
        ),
      ],
    );
  }

  /// Builds the account management section
  Widget _buildAccountSection(AuthProvider authProvider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Account',
          style: AppConstants.headingSmall,
        ),
        const SizedBox(height: AppConstants.paddingM),
        
        _buildSettingsItem(
          icon: Icons.logout_outlined,
          title: 'Sign Out',
          subtitle: 'Sign out of your account',
          textColor: AppConstants.warningColor,
          onTap: () => _handleSignOut(authProvider),
        ),
        
        _buildSettingsItem(
          icon: Icons.delete_forever_outlined,
          title: 'Delete Account',
          subtitle: 'Permanently delete your account and all data',
          textColor: AppConstants.errorColor,
          onTap: () => _handleDeleteAccount(authProvider),
        ),
      ],
    );
  }

  /// Builds a settings list item
  Widget _buildSettingsItem({
    required IconData icon,
    required String title,
    required String subtitle,
    Widget? trailing,
    Color? textColor,
    required VoidCallback onTap,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppConstants.paddingS),
      child: ListTile(
        leading: Icon(
          icon,
          color: textColor ?? AppConstants.primaryTextColor,
        ),
        title: Text(
          title,
          style: AppConstants.bodyLarge.copyWith(
            color: textColor,
            fontWeight: FontWeight.w500,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: AppConstants.bodySmall,
        ),
        trailing: trailing ?? const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }

  /// Navigate to edit profile screen
  Future<void> _navigateToEditProfile(UserModel user) async {
    final result = await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => EditProfileScreen(user: user),
      ),
    );
    
    if (result is UserModel) {
      // Profile was updated, refresh the current user
      final userProvider = Provider.of<UserProvider>(context, listen: false);
      userProvider.setCurrentUser(result);
    }
  }

  /// Navigate to genre selection screen
  Future<void> _navigateToGenreSelection(UserModel user) async {
    final result = await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => GenreSelectionScreen(currentUser: user),
      ),
    );
    
    if (result is UserModel) {
      // Genres were updated, refresh the current user
      final userProvider = Provider.of<UserProvider>(context, listen: false);
      userProvider.setCurrentUser(result);
    }
  }

  /// Navigate to city change screen
  Future<void> _navigateToCityChange(UserModel user) async {
    final result = await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => CityChangeScreen(currentUser: user),
      ),
    );
    
    if (result is UserModel) {
      // City was updated, refresh the current user
      final userProvider = Provider.of<UserProvider>(context, listen: false);
      userProvider.setCurrentUser(result);
    }
  }

  /// Handle Spotify reconnection
  Future<void> _handleSpotifyReconnection() async {
    try {
      setState(() {
        _isLoading = true;
      });

      // Clear existing tokens
      await _spotifyService.clearStoredData();
      
      // Perform OAuth flow
      final tokens = await _spotifyService.performOAuthFlow();
      final spotifyUserId = await _spotifyService.getStoredUserId();
      
      // Update user with new Spotify connection
      final userProvider = Provider.of<UserProvider>(context, listen: false);
      final currentUser = userProvider.currentUser!;
      
      final updatedUser = currentUser.copyWith(
        spotifyUserId: spotifyUserId,
        spotifyConnected: true,
        lastActive: DateTime.now(),
      );
      
      await _databaseService.updateUser(updatedUser);
      userProvider.setCurrentUser(updatedUser);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(AppConstants.successSpotifyConnected),
            backgroundColor: AppConstants.successColor,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to connect Spotify: $e'),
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

  /// Toggle map visibility
  Future<void> _toggleMapVisibility(UserModel user, bool showOnMap) async {
    try {
      final updatedUser = user.copyWith(
        showOnMap: showOnMap,
        lastActive: DateTime.now(),
      );
      
      await _databaseService.updateUser(updatedUser);
      
      final userProvider = Provider.of<UserProvider>(context, listen: false);
      userProvider.setCurrentUser(updatedUser);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              showOnMap 
                  ? 'You now appear on the map'
                  : 'You are now hidden from the map',
            ),
            backgroundColor: AppConstants.successColor,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to update map visibility: $e'),
            backgroundColor: AppConstants.errorColor,
          ),
        );
      }
    }
  }

  /// Handle sign out
  Future<void> _handleSignOut(AuthProvider authProvider) async {
    final confirmed = await _showConfirmationDialog(
      title: 'Sign Out',
      content: 'Are you sure you want to sign out?',
      confirmText: 'Sign Out',
      isDestructive: false,
    );
    
    if (confirmed) {
      try {
        setState(() {
          _isLoading = true;
        });
        
        // Clear user data
        final userProvider = Provider.of<UserProvider>(context, listen: false);
        userProvider.clearUser();
        
        // Sign out
        await authProvider.signOut();
        
        if (mounted) {
          Navigator.of(context).pushNamedAndRemoveUntil(
            '/auth',
            (route) => false,
          );
        }
      } catch (e) {
        setState(() {
          _isLoading = false;
        });
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to sign out: $e'),
              backgroundColor: AppConstants.errorColor,
            ),
          );
        }
      }
    }
  }

  /// Handle account deletion
  Future<void> _handleDeleteAccount(AuthProvider authProvider) async {
    final confirmed = await _showConfirmationDialog(
      title: 'Delete Account',
      content: 'Are you sure you want to permanently delete your account? This action cannot be undone and all your data will be lost.',
      confirmText: 'Delete Account',
      isDestructive: true,
    );
    
    if (confirmed) {
      try {
        setState(() {
          _isLoading = true;
        });
        
        // Delete user data from Firestore
        final userProvider = Provider.of<UserProvider>(context, listen: false);
        final currentUser = userProvider.currentUser!;
        
        await _databaseService.deleteUser(currentUser.id);
        
        // Clear Spotify data
        await _spotifyService.clearStoredData();
        
        // Clear user provider
        userProvider.clearUser();
        
        // Delete Firebase Auth account
        final success = await authProvider.deleteAccount();
        
        if (success && mounted) {
          Navigator.of(context).pushNamedAndRemoveUntil(
            '/auth',
            (route) => false,
          );
          
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Account deleted successfully'),
              backgroundColor: AppConstants.successColor,
            ),
          );
        }
      } catch (e) {
        setState(() {
          _isLoading = false;
        });
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to delete account: $e'),
              backgroundColor: AppConstants.errorColor,
            ),
          );
        }
      }
    }
  }

  /// Show confirmation dialog
  Future<bool> _showConfirmationDialog({
    required String title,
    required String content,
    required String confirmText,
    required bool isDestructive,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(content),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: isDestructive
                ? ElevatedButton.styleFrom(
                    backgroundColor: AppConstants.errorColor,
                  )
                : null,
            child: Text(confirmText),
          ),
        ],
      ),
    );
    
    return result ?? false;
  }
}