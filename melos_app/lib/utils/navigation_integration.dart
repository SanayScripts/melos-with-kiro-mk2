import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../screens/user_profile_screen.dart';
import '../screens/chat_screen.dart';
import '../screens/community_detail_screen.dart';
import '../screens/create_community_screen.dart';
import '../screens/create_post_screen.dart';
import '../screens/edit_profile_screen.dart';
import '../screens/settings_screen.dart';
import '../screens/genre_selection_screen.dart';
import '../screens/city_change_screen.dart';
import '../models/community_model.dart';
import '../models/conversation_model.dart';

/// Navigation integration helper to ensure consistent navigation throughout the app
class NavigationIntegration {
  /// Navigate to user profile screen
  static Future<void> navigateToUserProfile(
    BuildContext context,
    UserModel user, {
    bool isCurrentUser = false,
  }) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => UserProfileScreen(
          user: user,
          isCurrentUser: isCurrentUser,
        ),
      ),
    );
  }

  /// Navigate to chat screen
  static Future<void> navigateToChat(
    BuildContext context,
    ConversationModel conversation,
  ) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => ChatScreen(
          conversationId: conversation.id,
          otherParticipantName: 'Chat', // TODO: Get current user ID to determine other participant
        ),
      ),
    );
  }

  /// Navigate to chat screen with user (creates conversation if needed)
  static Future<void> navigateToChatWithUser(
    BuildContext context,
    UserModel otherUser,
  ) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => ChatScreen(
          conversationId: '', // Will be created if needed
          otherParticipantName: otherUser.displayName,
        ),
      ),
    );
  }

  /// Navigate to community detail screen
  static Future<void> navigateToCommunityDetail(
    BuildContext context,
    CommunityModel community,
  ) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => CommunityDetailScreen(community: community),
      ),
    );
  }

  /// Navigate to create community screen
  static Future<void> navigateToCreateCommunity(BuildContext context) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const CreateCommunityScreen(),
      ),
    );
  }

  /// Navigate to create post screen
  static Future<void> navigateToCreatePost(
    BuildContext context,
    CommunityModel community,
  ) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => CreatePostScreen(community: community),
      ),
    );
  }

  /// Navigate to edit profile screen
  static Future<void> navigateToEditProfile(
    BuildContext context,
    UserModel user,
  ) async {
    final result = await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => EditProfileScreen(user: user),
      ),
    );
    return result;
  }

  /// Navigate to settings screen
  static Future<void> navigateToSettings(BuildContext context) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const SettingsScreen(),
      ),
    );
  }

  /// Navigate to genre selection screen
  static Future<void> navigateToGenreSelection(
    BuildContext context,
    UserModel user,
  ) async {
    final result = await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => GenreSelectionScreen(currentUser: user),
      ),
    );
    return result;
  }

  /// Navigate to city change screen
  static Future<void> navigateToCityChange(
    BuildContext context,
    UserModel user,
  ) async {
    final result = await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => CityChangeScreen(currentUser: user),
      ),
    );
    return result;
  }

  /// Navigate back with result
  static void navigateBack(BuildContext context, [dynamic result]) {
    Navigator.of(context).pop(result);
  }

  /// Navigate back to root (home)
  static void navigateToHome(BuildContext context) {
    Navigator.of(context).pushNamedAndRemoveUntil(
      '/home',
      (route) => false,
    );
  }

  /// Navigate to login and clear stack
  static void navigateToLogin(BuildContext context) {
    Navigator.of(context).pushNamedAndRemoveUntil(
      '/login',
      (route) => false,
    );
  }

  /// Navigate to onboarding and clear stack
  static void navigateToOnboarding(BuildContext context) {
    Navigator.of(context).pushNamedAndRemoveUntil(
      '/onboarding',
      (route) => false,
    );
  }

  /// Show confirmation dialog
  static Future<bool> showConfirmationDialog(
    BuildContext context, {
    required String title,
    required String message,
    String confirmText = 'Confirm',
    String cancelText = 'Cancel',
    bool isDestructive = false,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(cancelText),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: isDestructive
                ? TextButton.styleFrom(
                    foregroundColor: Colors.red,
                  )
                : null,
            child: Text(confirmText),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  /// Show error dialog
  static Future<void> showErrorDialog(
    BuildContext context, {
    required String title,
    required String message,
    String buttonText = 'OK',
  }) async {
    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(buttonText),
          ),
        ],
      ),
    );
  }

  /// Show success snackbar
  static void showSuccessSnackBar(
    BuildContext context,
    String message,
  ) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  /// Show error snackbar
  static void showErrorSnackBar(
    BuildContext context,
    String message,
  ) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  /// Show info snackbar
  static void showInfoSnackBar(
    BuildContext context,
    String message,
  ) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}