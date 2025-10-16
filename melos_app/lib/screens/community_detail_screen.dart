import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/community_provider.dart';
import '../providers/auth_provider.dart';
import '../models/community_model.dart';
import '../models/post_model.dart';
import '../models/user_model.dart';
import '../widgets/loading_widgets.dart';
import '../widgets/empty_state_widgets.dart';
import '../widgets/error_widgets.dart';
import '../widgets/user_card.dart';
import '../utils/constants.dart';
import '../utils/helpers.dart';
import 'create_post_screen.dart';
import 'user_profile_screen.dart';

/// Community detail screen with member/posts tabs
class CommunityDetailScreen extends StatefulWidget {
  final CommunityModel community;

  const CommunityDetailScreen({
    super.key,
    required this.community,
  });

  @override
  State<CommunityDetailScreen> createState() => _CommunityDetailScreenState();
}

class _CommunityDetailScreenState extends State<CommunityDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late CommunityProvider _communityProvider;
  late AuthProvider _authProvider;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeData();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _initializeData() {
    _communityProvider = context.read<CommunityProvider>();
    _authProvider = context.read<AuthProvider>();
    
    _communityProvider.setCurrentCommunity(widget.community.id);
    _communityProvider.loadCommunityPosts(widget.community.id);
    _communityProvider.loadCommunityMembers(widget.community.memberIds);
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<CommunityProvider>(
      builder: (context, communityProvider, child) {
        final currentCommunity = communityProvider.currentCommunity ?? widget.community;
        final currentUser = _authProvider.currentUser;
        final isUserMember = currentUser != null && 
                            currentCommunity.memberIds.contains(currentUser.uid);

        return Scaffold(
          backgroundColor: AppConstants.backgroundColor,
          body: NestedScrollView(
            headerSliverBuilder: (context, innerBoxIsScrolled) {
              return [
                _buildSliverAppBar(currentCommunity, isUserMember),
                _buildSliverTabBar(),
              ];
            },
            body: TabBarView(
              controller: _tabController,
              children: [
                _buildPostsTab(currentCommunity, isUserMember),
                _buildMembersTab(),
              ],
            ),
          ),
          floatingActionButton: isUserMember ? _buildCreatePostButton() : null,
        );
      },
    );
  }

  /// Build the sliver app bar with community info
  Widget _buildSliverAppBar(CommunityModel community, bool isUserMember) {
    return SliverAppBar(
      expandedHeight: 200,
      pinned: true,
      backgroundColor: AppConstants.primaryPurple,
      flexibleSpace: FlexibleSpaceBar(
        title: Text(
          community.name,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        background: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                AppConstants.primaryPurple,
                AppConstants.primaryPurple.withOpacity(0.8),
              ],
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppConstants.paddingM),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 60), // Space for app bar
                _buildCommunityInfo(community),
                const SizedBox(height: AppConstants.paddingM),
                _buildActionButton(community, isUserMember),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Build community info section
  Widget _buildCommunityInfo(CommunityModel community) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(
              Icons.people,
              color: Colors.white70,
              size: AppConstants.iconS,
            ),
            const SizedBox(width: AppConstants.paddingXS),
            Text(
              '${community.memberCount} ${community.memberCount == 1 ? 'member' : 'members'}',
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 14,
              ),
            ),
            const SizedBox(width: AppConstants.paddingM),
            const Icon(
              Icons.location_on,
              color: Colors.white70,
              size: AppConstants.iconS,
            ),
            const SizedBox(width: AppConstants.paddingXS),
            Text(
              community.city,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 14,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppConstants.paddingS),
        Wrap(
          spacing: AppConstants.paddingS,
          children: community.genres.map((genre) => 
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppConstants.paddingS,
                vertical: AppConstants.paddingXS,
              ),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(AppConstants.radiusS),
              ),
              child: Text(
                genre,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ).toList(),
        ),
      ],
    );
  }

  /// Build action button (Join/Leave)
  Widget _buildActionButton(CommunityModel community, bool isUserMember) {
    final currentUser = _authProvider.currentUser;
    if (currentUser == null) return const SizedBox.shrink();

    return ElevatedButton(
      onPressed: () => _handleMembershipToggle(community, isUserMember),
      style: ElevatedButton.styleFrom(
        backgroundColor: isUserMember ? Colors.white.withOpacity(0.2) : Colors.white,
        foregroundColor: isUserMember ? Colors.white : AppConstants.primaryPurple,
        side: isUserMember ? const BorderSide(color: Colors.white) : null,
      ),
      child: Text(isUserMember ? 'Leave Community' : 'Join Community'),
    );
  }

  /// Build sliver tab bar
  Widget _buildSliverTabBar() {
    return SliverPersistentHeader(
      pinned: true,
      delegate: _SliverTabBarDelegate(
        TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Posts'),
            Tab(text: 'Members'),
          ],
          labelColor: AppConstants.primaryPurple,
          unselectedLabelColor: AppConstants.lightTextColor,
          indicatorColor: AppConstants.primaryPurple,
        ),
      ),
    );
  }

  /// Build posts tab content
  Widget _buildPostsTab(CommunityModel community, bool isUserMember) {
    return Consumer<CommunityProvider>(
      builder: (context, communityProvider, child) {
        if (communityProvider.isLoadingPosts) {
          return const LoadingSpinner(message: 'Loading posts...');
        }

        if (communityProvider.error != null) {
          return AppErrorWidget(
            title: 'Error Loading Posts',
            message: communityProvider.error!,
            onRetry: () => communityProvider.loadCommunityPosts(community.id),
          );
        }

        final posts = communityProvider.currentCommunityPosts;

        if (posts.isEmpty) {
          return EmptyStateWidget(
            icon: Icons.post_add,
            title: 'No posts yet',
            message: isUserMember 
                ? 'Be the first to share something with the community!'
                : 'Join the community to see and create posts.',
            buttonText: isUserMember ? 'Create Post' : null,
            onAction: isUserMember ? _navigateToCreatePost : null,
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(AppConstants.paddingM),
          itemCount: posts.length,
          itemBuilder: (context, index) {
            return _buildPostCard(posts[index]);
          },
        );
      },
    );
  }

  /// Build members tab content
  Widget _buildMembersTab() {
    return Consumer<CommunityProvider>(
      builder: (context, communityProvider, child) {
        if (communityProvider.isLoadingMembers) {
          return const LoadingSpinner(message: 'Loading members...');
        }

        final members = communityProvider.currentCommunityMembers;

        if (members.isEmpty) {
          return const EmptyStateWidget(
            icon: Icons.people_outline,
            title: 'No members found',
            message: 'Unable to load community members.',
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(AppConstants.paddingM),
          itemCount: members.length,
          itemBuilder: (context, index) {
            return _buildMemberCard(members[index]);
          },
        );
      },
    );
  }

  /// Build post card
  Widget _buildPostCard(PostModel post) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppConstants.paddingM),
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.paddingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: AppConstants.primaryPurple,
                  child: Text(
                    post.authorName.isNotEmpty ? post.authorName[0].toUpperCase() : '?',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: AppConstants.paddingM),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        post.authorName,
                        style: AppConstants.label,
                      ),
                      Text(
                        AppHelpers.formatPostTime(post.timestamp),
                        style: AppConstants.caption,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppConstants.paddingM),
            Text(
              post.text,
              style: AppConstants.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }

  /// Build member card
  Widget _buildMemberCard(UserModel member) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppConstants.paddingS),
      child: ListTile(
        leading: CircleAvatar(
          backgroundImage: member.profilePhotoUrl.isNotEmpty
              ? NetworkImage(member.profilePhotoUrl)
              : null,
          backgroundColor: AppConstants.primaryPurple,
          child: member.profilePhotoUrl.isEmpty
              ? Text(
                  member.displayName.isNotEmpty ? member.displayName[0].toUpperCase() : '?',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                )
              : null,
        ),
        title: Text(member.displayName),
        subtitle: Text(member.city),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: () => _navigateToUserProfile(member),
      ),
    );
  }

  /// Build create post floating action button
  Widget _buildCreatePostButton() {
    return FloatingActionButton(
      onPressed: _navigateToCreatePost,
      backgroundColor: AppConstants.primaryPurple,
      child: const Icon(Icons.add),
    );
  }

  /// Handle membership toggle (join/leave)
  void _handleMembershipToggle(CommunityModel community, bool isCurrentlyMember) async {
    final currentUser = _authProvider.currentUser;
    if (currentUser == null) return;

    final communityProvider = context.read<CommunityProvider>();
    bool success;

    if (isCurrentlyMember) {
      success = await communityProvider.leaveCommunity(community.id, currentUser.uid);
    } else {
      success = await communityProvider.joinCommunity(community.id, currentUser.uid);
    }

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(isCurrentlyMember 
              ? 'Left ${community.name}' 
              : 'Joined ${community.name}!'),
          backgroundColor: AppConstants.successColor,
        ),
      );
      
      // Reload members if we're on the members tab
      if (_tabController.index == 1) {
        final updatedCommunity = communityProvider.currentCommunity ?? community;
        communityProvider.loadCommunityMembers(updatedCommunity.memberIds);
      }
    } else if (mounted && communityProvider.error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(communityProvider.error!),
          backgroundColor: AppConstants.errorColor,
        ),
      );
    }
  }

  /// Navigate to create post screen
  void _navigateToCreatePost() {
    final currentCommunity = _communityProvider.currentCommunity ?? widget.community;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => CreatePostScreen(community: currentCommunity),
      ),
    );
  }

  /// Navigate to user profile screen
  void _navigateToUserProfile(UserModel user) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => UserProfileScreen(user: user),
      ),
    );
  }
}

/// Custom sliver tab bar delegate
class _SliverTabBarDelegate extends SliverPersistentHeaderDelegate {
  final TabBar tabBar;

  _SliverTabBarDelegate(this.tabBar);

  @override
  double get minExtent => tabBar.preferredSize.height;

  @override
  double get maxExtent => tabBar.preferredSize.height;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: AppConstants.backgroundColor,
      child: tabBar,
    );
  }

  @override
  bool shouldRebuild(covariant SliverPersistentHeaderDelegate oldDelegate) {
    return false;
  }
}