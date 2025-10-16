import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/feed_provider.dart';
import '../providers/auth_provider.dart';
import '../widgets/user_card.dart';
import '../widgets/skeleton_widgets.dart';
import '../widgets/empty_state_widgets.dart';
import '../widgets/error_widgets.dart';
import '../widgets/optimized_image_widgets.dart';
import '../widgets/network_status_widget.dart';
import '../widgets/responsive_layout_widgets.dart';
import '../services/offline_data_manager.dart';
import '../utils/constants.dart';

/// Home feed screen displaying user profiles in a vertical scrolling layout
class HomeFeedScreen extends StatefulWidget {
  const HomeFeedScreen({super.key});

  @override
  State<HomeFeedScreen> createState() => _HomeFeedScreenState();
}

class _HomeFeedScreenState extends State<HomeFeedScreen> {
  late ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    
    // Initialize feed when screen loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeFeed();
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  /// Initialize the feed with current user data
  void _initializeFeed() {
    final authProvider = context.read<AuthProvider>();
    final feedProvider = context.read<FeedProvider>();
    
    if (authProvider.currentUser != null) {
      // TODO: Convert Firebase User to UserModel or change initialize method
      // feedProvider.initialize(authProvider.currentUser!);
    }
  }

  /// Handle pull-to-refresh
  Future<void> _handleRefresh() async {
    final feedProvider = context.read<FeedProvider>();
    await feedProvider.refreshFeed();
  }

  /// Navigate to user profile detail screen
  void _navigateToUserProfile(String userId) {
    // TODO: Navigate to user profile detail screen
    // This will be implemented in task 10.1
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('User profile navigation - Coming in next task'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppConstants.backgroundColor,
      appBar: _buildAppBar(),
      body: Column(
        children: [
          const NetworkStatusWidget(),
          Expanded(
            child: Consumer<FeedProvider>(
              builder: (context, feedProvider, child) {
                if (feedProvider.isLoading && !feedProvider.isRefreshing) {
                  return _buildLoadingState();
                }

                if (feedProvider.hasError) {
                  return _buildErrorState(feedProvider.error!);
                }

                if (feedProvider.isEmpty) {
                  return _buildEmptyState();
                }

                return _buildFeedContent(feedProvider);
              },
            ),
          ),
        ],
      ),
    );
  }

  /// Build the app bar
  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      title: const Text(
        'Discover',
        style: AppConstants.headingMedium,
      ),
      centerTitle: false,
      actions: [
        const NetworkStatusIndicator(),
        const SizedBox(width: AppConstants.paddingS),
        IconButton(
          onPressed: _handleRefresh,
          icon: const Icon(
            Icons.refresh,
            color: AppConstants.primaryPurple,
          ),
        ),
      ],
    );
  }

  /// Build the loading state with skeleton cards
  Widget _buildLoadingState() {
    return RefreshIndicator(
      onRefresh: _handleRefresh,
      color: AppConstants.primaryPurple,
      child: ListView.builder(
        controller: _scrollController,
        padding: const EdgeInsets.symmetric(vertical: AppConstants.paddingM),
        itemCount: 5, // Show 5 skeleton cards
        itemBuilder: (context, index) {
          return const Padding(
            padding: EdgeInsets.only(bottom: AppConstants.paddingM),
            child: SkeletonUserCard(),
          );
        },
      ),
    );
  }

  /// Build the error state
  Widget _buildErrorState(String error) {
    return RefreshIndicator(
      onRefresh: _handleRefresh,
      color: AppConstants.primaryPurple,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: SizedBox(
          height: MediaQuery.of(context).size.height - 200,
          child: AppErrorWidget(
            title: 'Error Loading Feed',
            message: error,
            onRetry: () {
              final feedProvider = context.read<FeedProvider>();
              feedProvider.loadFeed();
            },
          ),
        ),
      ),
    );
  }

  /// Build the empty state
  Widget _buildEmptyState() {
    return RefreshIndicator(
      onRefresh: _handleRefresh,
      color: AppConstants.primaryPurple,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: SizedBox(
          height: MediaQuery.of(context).size.height - 200,
          child: const EmptyStateWidget(
            icon: Icons.people_outline,
            title: AppConstants.emptyFeedTitle,
            message: AppConstants.emptyFeedMessage,
          ),
        ),
      ),
    );
  }

  /// Build the main feed content with lazy loading
  Widget _buildFeedContent(FeedProvider feedProvider) {
    final userCards = feedProvider.filteredUsers.map((user) {
      final topArtists = feedProvider.getTopArtists(user.id);
      final matchPercentage = feedProvider.getMatchPercentage(user.id);

      return Padding(
        padding: const EdgeInsets.only(bottom: AppConstants.paddingM),
        child: UserCard(
          user: user,
          topArtists: topArtists,
          matchPercentage: matchPercentage,
          onTap: () => _navigateToUserProfile(user.id),
          onViewProfile: () => _navigateToUserProfile(user.id),
        ),
      );
    }).toList();

    return OfflineAwarePullToRefresh(
      onRefresh: _handleRefresh,
      child: LazyImageListView(
        controller: _scrollController,
        padding: const EdgeInsets.symmetric(vertical: AppConstants.paddingM),
        children: userCards,
      ),
    );
  }
}