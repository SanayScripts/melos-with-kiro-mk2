import 'package:flutter/material.dart';
import '../utils/constants.dart';

/// Generic empty state widget with actionable messages
class EmptyStateWidget extends StatelessWidget {
  final String title;
  final String message;
  final IconData? icon;
  final String? buttonText;
  final VoidCallback? onAction;
  final Widget? customIllustration;

  const EmptyStateWidget({
    super.key,
    required this.title,
    required this.message,
    this.icon,
    this.buttonText,
    this.onAction,
    this.customIllustration,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.paddingL),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (customIllustration != null) ...[
              customIllustration!,
            ] else ...[
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: AppConstants.surfaceColor,
                  borderRadius: BorderRadius.circular(60),
                ),
                child: Icon(
                  icon ?? Icons.inbox_outlined,
                  size: AppConstants.iconXL * 1.5,
                  color: AppConstants.lightTextColor,
                ),
              ),
            ],
            const SizedBox(height: AppConstants.paddingL),
            Text(
              title,
              style: AppConstants.headingSmall.copyWith(
                color: AppConstants.secondaryTextColor,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppConstants.paddingM),
            Text(
              message,
              style: AppConstants.bodyMedium.copyWith(
                color: AppConstants.lightTextColor,
              ),
              textAlign: TextAlign.center,
            ),
            if (buttonText != null && onAction != null) ...[
              const SizedBox(height: AppConstants.paddingL),
              ElevatedButton(
                onPressed: onAction,
                child: Text(buttonText!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Empty feed state widget
class EmptyFeedWidget extends StatelessWidget {
  final VoidCallback? onRefresh;

  const EmptyFeedWidget({
    super.key,
    this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    return EmptyStateWidget(
      title: AppConstants.emptyFeedTitle,
      message: AppConstants.emptyFeedMessage,
      icon: Icons.people_outline,
      buttonText: 'Refresh',
      onAction: onRefresh,
    );
  }
}

/// Empty communities state widget
class EmptyCommunitiesWidget extends StatelessWidget {
  final VoidCallback? onCreateCommunity;

  const EmptyCommunitiesWidget({
    super.key,
    this.onCreateCommunity,
  });

  @override
  Widget build(BuildContext context) {
    return EmptyStateWidget(
      title: AppConstants.emptyCommunitiesTitle,
      message: AppConstants.emptyCommunitiesMessage,
      icon: Icons.groups_outlined,
      buttonText: 'Create Community',
      onAction: onCreateCommunity,
    );
  }
}

/// Empty messages state widget
class EmptyMessagesWidget extends StatelessWidget {
  final VoidCallback? onStartChatting;

  const EmptyMessagesWidget({
    super.key,
    this.onStartChatting,
  });

  @override
  Widget build(BuildContext context) {
    return EmptyStateWidget(
      title: AppConstants.emptyMessagesTitle,
      message: AppConstants.emptyMessagesMessage,
      icon: Icons.chat_bubble_outline,
      buttonText: 'Discover People',
      onAction: onStartChatting,
    );
  }
}

/// Empty map state widget
class EmptyMapWidget extends StatelessWidget {
  final VoidCallback? onRefresh;

  const EmptyMapWidget({
    super.key,
    this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    return EmptyStateWidget(
      title: AppConstants.emptyMapTitle,
      message: AppConstants.emptyMapMessage,
      icon: Icons.location_on_outlined,
      buttonText: 'Refresh',
      onAction: onRefresh,
    );
  }
}

/// Empty search results widget
class EmptySearchWidget extends StatelessWidget {
  final String searchQuery;
  final VoidCallback? onClearSearch;

  const EmptySearchWidget({
    super.key,
    required this.searchQuery,
    this.onClearSearch,
  });

  @override
  Widget build(BuildContext context) {
    return EmptyStateWidget(
      title: 'No results found',
      message: 'No results found for "$searchQuery". Try a different search term.',
      icon: Icons.search_off,
      buttonText: 'Clear Search',
      onAction: onClearSearch,
    );
  }
}

/// Empty community posts widget
class EmptyCommunityPostsWidget extends StatelessWidget {
  final VoidCallback? onCreatePost;

  const EmptyCommunityPostsWidget({
    super.key,
    this.onCreatePost,
  });

  @override
  Widget build(BuildContext context) {
    return EmptyStateWidget(
      title: 'No posts yet',
      message: 'Be the first to start a conversation in this community.',
      icon: Icons.post_add_outlined,
      buttonText: 'Create Post',
      onAction: onCreatePost,
    );
  }
}

/// Empty conversation widget
class EmptyConversationWidget extends StatelessWidget {
  final String? otherUserName;

  const EmptyConversationWidget({
    super.key,
    this.otherUserName,
  });

  @override
  Widget build(BuildContext context) {
    return EmptyStateWidget(
      title: 'Start the conversation',
      message: otherUserName != null 
          ? 'Say hello to $otherUserName and start chatting about music!'
          : 'Send your first message to start the conversation.',
      icon: Icons.waving_hand_outlined,
    );
  }
}

/// Compact empty state for smaller spaces
class CompactEmptyStateWidget extends StatelessWidget {
  final String message;
  final IconData? icon;
  final VoidCallback? onAction;
  final String? actionText;

  const CompactEmptyStateWidget({
    super.key,
    required this.message,
    this.icon,
    this.onAction,
    this.actionText,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppConstants.paddingL),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon ?? Icons.inbox_outlined,
            size: AppConstants.iconL,
            color: AppConstants.lightTextColor,
          ),
          const SizedBox(height: AppConstants.paddingM),
          Text(
            message,
            style: AppConstants.bodyMedium.copyWith(
              color: AppConstants.lightTextColor,
            ),
            textAlign: TextAlign.center,
          ),
          if (actionText != null && onAction != null) ...[
            const SizedBox(height: AppConstants.paddingM),
            TextButton(
              onPressed: onAction,
              child: Text(actionText!),
            ),
          ],
        ],
      ),
    );
  }
}

/// No internet connection empty state
class NoInternetWidget extends StatelessWidget {
  final VoidCallback? onRetry;

  const NoInternetWidget({
    super.key,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return EmptyStateWidget(
      title: 'No Internet Connection',
      message: 'Please check your internet connection and try again.',
      icon: Icons.wifi_off,
      buttonText: 'Try Again',
      onAction: onRetry,
    );
  }
}

/// Spotify not connected empty state
class SpotifyNotConnectedWidget extends StatelessWidget {
  final VoidCallback? onConnect;

  const SpotifyNotConnectedWidget({
    super.key,
    this.onConnect,
  });

  @override
  Widget build(BuildContext context) {
    return EmptyStateWidget(
      title: 'Connect Spotify',
      message: 'Connect your Spotify account to see music preferences and discover people with similar taste.',
      icon: Icons.music_note_outlined,
      buttonText: 'Connect Spotify',
      onAction: onConnect,
    );
  }
}

/// Location permission denied empty state
class LocationPermissionDeniedWidget extends StatelessWidget {
  final VoidCallback? onRequestPermission;

  const LocationPermissionDeniedWidget({
    super.key,
    this.onRequestPermission,
  });

  @override
  Widget build(BuildContext context) {
    return EmptyStateWidget(
      title: 'Location Permission Required',
      message: 'Enable location access to discover music lovers near you.',
      icon: Icons.location_off,
      buttonText: 'Enable Location',
      onAction: onRequestPermission,
    );
  }
}