import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/community_provider.dart';
import '../providers/auth_provider.dart';
import '../widgets/community_card.dart';
import '../widgets/loading_widgets.dart';
import '../widgets/empty_state_widgets.dart';
import '../widgets/error_widgets.dart';
import '../utils/constants.dart';
import '../models/community_model.dart';
import 'create_community_screen.dart';
import 'community_detail_screen.dart';

/// Main communities screen with browsing and search functionality
class CommunitiesScreen extends StatefulWidget {
  const CommunitiesScreen({super.key});

  @override
  State<CommunitiesScreen> createState() => _CommunitiesScreenState();
}

class _CommunitiesScreenState extends State<CommunitiesScreen> {
  final TextEditingController _searchController = TextEditingController();
  late CommunityProvider _communityProvider;
  late AuthProvider _authProvider;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadInitialData();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _loadInitialData() {
    _communityProvider = context.read<CommunityProvider>();
    _authProvider = context.read<AuthProvider>();
    
    _communityProvider.loadCommunities();
    if (_authProvider.currentUser != null) {
      _communityProvider.loadUserCommunities(_authProvider.currentUser!.uid);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<CommunityProvider>(
      builder: (context, communityProvider, child) {
        return Scaffold(
          backgroundColor: AppConstants.backgroundColor,
          appBar: _buildAppBar(),
          body: Column(
            children: [
              _buildSearchBar(),
              Expanded(
                child: _buildBody(communityProvider),
              ),
            ],
          ),
          floatingActionButton: _buildCreateButton(),
        );
      },
    );
  }

  /// Build the app bar
  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: const Text('Communities'),
      backgroundColor: AppConstants.backgroundColor,
      elevation: 0,
      actions: [
        IconButton(
          icon: const Icon(Icons.refresh),
          onPressed: () {
            context.read<CommunityProvider>().refresh();
          },
        ),
      ],
    );
  }

  /// Build the search bar
  Widget _buildSearchBar() {
    return Container(
      padding: const EdgeInsets.all(AppConstants.paddingM),
      child: TextField(
        controller: _searchController,
        decoration: InputDecoration(
          hintText: 'Search communities by name or genre...',
          prefixIcon: const Icon(Icons.search),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                    context.read<CommunityProvider>().clearSearch();
                  },
                )
              : null,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppConstants.radiusM),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: AppConstants.cardColor,
        ),
        onChanged: (query) {
          setState(() {}); // Update suffixIcon visibility
          context.read<CommunityProvider>().searchCommunities(query);
        },
      ),
    );
  }

  /// Build the main body content
  Widget _buildBody(CommunityProvider communityProvider) {
    if (communityProvider.isLoading) {
      return const LoadingSpinner(message: 'Loading communities...');
    }

    if (communityProvider.error != null) {
      return AppErrorWidget(
        title: 'Error Loading Communities',
        message: communityProvider.error!,
        onRetry: () => communityProvider.refresh(),
      );
    }

    final communities = communityProvider.filteredCommunities;

    if (communities.isEmpty) {
      return _buildEmptyState();
    }

    return RefreshIndicator(
      onRefresh: () => communityProvider.refresh(),
      child: ListView.builder(
        padding: const EdgeInsets.only(
          bottom: AppConstants.paddingXL * 2, // Space for FAB
        ),
        itemCount: communities.length,
        itemBuilder: (context, index) {
          final community = communities[index];
          final currentUser = context.read<AuthProvider>().currentUser;
          final isJoined = currentUser != null && 
                          communityProvider.isUserMember(community.id, currentUser.uid);

          return CommunityCard(
            community: community,
            isJoined: isJoined,
            onTap: () => _navigateToCommunityDetail(community),
            onJoin: () => _handleJoinCommunity(community),
          );
        },
      ),
    );
  }

  /// Build empty state based on search query
  Widget _buildEmptyState() {
    if (_searchController.text.isNotEmpty) {
      return EmptyStateWidget(
        icon: Icons.search_off,
        title: 'No communities found',
        message: 'Try searching with different keywords or create a new community.',
        buttonText: 'Clear Search',
        onAction: () {
          _searchController.clear();
          context.read<CommunityProvider>().clearSearch();
        },
      );
    }

    return const EmptyStateWidget(
      icon: Icons.groups_outlined,
      title: 'No communities yet',
      message: 'Be the first to create a music community in your area!',
      buttonText: 'Create Community',
    );
  }

  /// Build the create community floating action button
  Widget _buildCreateButton() {
    return FloatingActionButton.extended(
      onPressed: _navigateToCreateCommunity,
      backgroundColor: AppConstants.primaryPurple,
      icon: const Icon(Icons.add),
      label: const Text('Create'),
    );
  }

  /// Navigate to community detail screen
  void _navigateToCommunityDetail(CommunityModel community) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => CommunityDetailScreen(community: community),
      ),
    );
  }

  /// Navigate to create community screen
  void _navigateToCreateCommunity() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const CreateCommunityScreen(),
      ),
    );
  }

  /// Handle joining a community
  void _handleJoinCommunity(CommunityModel community) async {
    final currentUser = context.read<AuthProvider>().currentUser;
    if (currentUser == null) return;

    final communityProvider = context.read<CommunityProvider>();
    final success = await communityProvider.joinCommunity(community.id, currentUser.uid);

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Joined ${community.name}!'),
          backgroundColor: AppConstants.successColor,
        ),
      );
    } else if (mounted && communityProvider.error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(communityProvider.error!),
          backgroundColor: AppConstants.errorColor,
        ),
      );
    }
  }
}