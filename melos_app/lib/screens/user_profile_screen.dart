import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/user_model.dart';
import '../models/music_profile_model.dart';
import '../models/community_model.dart';
import '../models/spotify_models.dart';
import '../providers/auth_provider.dart';
import '../providers/music_provider.dart';
import '../providers/message_provider.dart';
import '../services/database_service.dart';
import '../utils/constants.dart';
import '../utils/date_utils.dart';
import '../utils/helpers.dart';
import '../widgets/loading_widgets.dart';
import '../widgets/error_widgets.dart';
import '../widgets/responsive_layout_widgets.dart';
import 'chat_screen.dart';

/// User profile detail screen showing full profile information
/// with About, Music Taste, and Communities sections
class UserProfileScreen extends StatefulWidget {
  final UserModel user;
  final bool isCurrentUser;

  const UserProfileScreen({
    super.key,
    required this.user,
    this.isCurrentUser = false,
  });

  @override
  State<UserProfileScreen> createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends State<UserProfileScreen> {
  final DatabaseService _databaseService = DatabaseService();
  MusicProfileModel? _musicProfile;
  List<CommunityModel> _userCommunities = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadProfileData();
  }

  Future<void> _loadProfileData() async {
    try {
      setState(() {
        _isLoading = true;
        _error = null;
      });

      // Load music profile and communities in parallel
      final results = await Future.wait([
        _databaseService.getMusicProfile(widget.user.id),
        _databaseService.getUserCommunities(widget.user.id),
      ]);

      setState(() {
        _musicProfile = results[0] as MusicProfileModel?;
        _userCommunities = results[1] as List<CommunityModel>;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Failed to load profile data: $e';
        _isLoading = false;
      });
    }
  }

  Future<void> _sendMessage() async {
    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final messageProvider = Provider.of<MessageProvider>(context, listen: false);
      final currentUserId = authProvider.currentUserId;
      
      if (currentUserId == null) return;

      // Show loading indicator
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(
          child: CircularProgressIndicator(
            color: AppConstants.primaryPurple,
          ),
        ),
      );

      // Create or find existing conversation
      final conversationId = await messageProvider.createOrGetConversation(widget.user.id);

      // Hide loading indicator
      if (mounted) Navigator.of(context).pop();

      if (conversationId != null && mounted) {
        // Navigate to chat screen
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => ChatScreen(
              conversationId: conversationId,
              otherParticipantName: widget.user.displayName,
            ),
          ),
        );
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to create conversation'),
            backgroundColor: AppConstants.errorColor,
          ),
        );
      }
    } catch (e) {
      // Hide loading indicator if still showing
      if (mounted && Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      }
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to start conversation: $e'),
            backgroundColor: AppConstants.errorColor,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _isLoading
          ? const LoadingScreen()
          : _error != null
              ? Scaffold(
                  body: AppErrorWidget(
                    title: 'Error Loading Profile',
                    message: _error!,
                    onRetry: _loadProfileData,
                  ),
                )
              : _buildProfileContent(),
    );
  }

  Widget _buildProfileContent() {
    return CustomScrollView(
      slivers: [
        _buildPhotoHeader(),
        SliverToBoxAdapter(
          child: ResponsiveLayoutWidgets.scrollableColumn(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            children: [
              _buildAboutSection(),
              _buildMusicTasteSection(),
              _buildCommunitiesSection(),
              if (!widget.isCurrentUser) _buildSendMessageButton(),
              const SizedBox(height: AppConstants.paddingXL),
            ],
          ),
        ),
      ],
    );
  }

  /// Builds the full-screen photo header with gradient overlay
  Widget _buildPhotoHeader() {
    return SliverAppBar(
      expandedHeight: 400,
      pinned: true,
      backgroundColor: AppConstants.primaryPurple,
      actions: widget.isCurrentUser
          ? [
              IconButton(
                onPressed: () async {
                  final result = await Navigator.pushNamed(
                    context,
                    '/edit-profile',
                    arguments: widget.user,
                  );
                  if (result is UserModel) {
                    // Refresh the profile data
                    setState(() {
                      // The parent widget should handle updating the user data
                    });
                  }
                },
                icon: const Icon(Icons.edit),
                tooltip: 'Edit Profile',
              ),
            ]
          : null,
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          fit: StackFit.expand,
          children: [
            // Profile photo
            CachedNetworkImage(
              imageUrl: widget.user.profilePhotoUrl,
              fit: BoxFit.cover,
              placeholder: (context, url) => Container(
                color: AppConstants.surfaceColor,
                child: const Center(
                  child: CircularProgressIndicator(
                    color: AppConstants.primaryPurple,
                  ),
                ),
              ),
              errorWidget: (context, url, error) => Container(
                color: AppConstants.surfaceColor,
                child: const Center(
                  child: Icon(
                    Icons.person,
                    size: AppConstants.iconXL * 2,
                    color: AppConstants.lightTextColor,
                  ),
                ),
              ),
            ),
            
            // Gradient overlay
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.black.withOpacity(0.7),
                  ],
                  stops: const [0.6, 1.0],
                ),
              ),
            ),
            
            // User name and city overlay
            Positioned(
              bottom: AppConstants.paddingXL,
              left: AppConstants.paddingM,
              right: AppConstants.paddingM,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.user.displayName,
                    style: AppConstants.headingLarge.copyWith(
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: AppConstants.paddingS),
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on,
                        size: AppConstants.iconM,
                        color: Colors.white70,
                      ),
                      const SizedBox(width: AppConstants.paddingXS),
                      Text(
                        widget.user.city,
                        style: AppConstants.bodyLarge.copyWith(
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Builds the About section with bio and join date
  Widget _buildAboutSection() {
    return ResponsiveLayoutWidgets.responsiveCard(
      margin: const EdgeInsets.all(AppConstants.paddingM),
      padding: const EdgeInsets.all(AppConstants.paddingM),
      child: ResponsiveLayoutWidgets.safeColumn(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ResponsiveLayoutWidgets.responsiveText(
            'About',
            style: AppConstants.headingSmall,
          ),
          const SizedBox(height: AppConstants.paddingM),
          
          if (widget.user.bio.isNotEmpty) ...[
            ResponsiveLayoutWidgets.responsiveText(
              widget.user.bio,
              style: AppConstants.bodyMedium,
              maxLines: 5,
            ),
            const SizedBox(height: AppConstants.paddingM),
          ],
          
          ResponsiveLayoutWidgets.safeRow(
            children: [
              const Icon(
                Icons.calendar_today,
                size: AppConstants.iconS,
                color: AppConstants.lightTextColor,
              ),
              const SizedBox(width: AppConstants.paddingS),
              ResponsiveLayoutWidgets.responsiveText(
                'Joined ${AppDateUtils.formatJoinDate(widget.user.createdAt)}',
                style: AppConstants.caption,
              ),
            ],
          ),
          
          const SizedBox(height: AppConstants.paddingS),
          
          // Genre tags
          Wrap(
            spacing: AppConstants.paddingS,
            runSpacing: AppConstants.paddingXS,
            children: widget.user.genres.map((genre) => _buildGenreChip(genre)).toList(),
          ),
        ],
      ),
    );
  }

  /// Builds the Music Taste section with Spotify data
  Widget _buildMusicTasteSection() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: AppConstants.paddingM),
      padding: const EdgeInsets.all(AppConstants.paddingM),
      decoration: BoxDecoration(
        color: AppConstants.cardBackground,
        borderRadius: BorderRadius.circular(AppConstants.radiusM),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.music_note,
                color: AppConstants.primaryPurple,
                size: AppConstants.iconM,
              ),
              const SizedBox(width: AppConstants.paddingS),
              Text(
                'Music Taste',
                style: AppConstants.headingSmall,
              ),
            ],
          ),
          const SizedBox(height: AppConstants.paddingM),
          
          if (_musicProfile != null && widget.user.spotifyConnected) ...[
            // Top Artists section
            if (_musicProfile!.topArtists.isNotEmpty) ...[
              Text(
                'Top Artists',
                style: AppConstants.label,
              ),
              const SizedBox(height: AppConstants.paddingS),
              _buildTopArtistsList(),
              const SizedBox(height: AppConstants.paddingM),
            ],
            
            // Recent Tracks section
            if (_musicProfile!.recentTracks.isNotEmpty) ...[
              Text(
                'Recently Played',
                style: AppConstants.label,
              ),
              const SizedBox(height: AppConstants.paddingS),
              _buildRecentTracksList(),
            ],
          ] else ...[
            // No Spotify data available
            Container(
              padding: const EdgeInsets.all(AppConstants.paddingM),
              decoration: BoxDecoration(
                color: AppConstants.surfaceColor,
                borderRadius: BorderRadius.circular(AppConstants.radiusS),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.music_off,
                    color: AppConstants.lightTextColor,
                    size: AppConstants.iconM,
                  ),
                  const SizedBox(width: AppConstants.paddingS),
                  Expanded(
                    child: Text(
                      widget.user.spotifyConnected
                          ? 'Music data not available'
                          : 'Spotify not connected',
                      style: AppConstants.bodyMedium.copyWith(
                        color: AppConstants.lightTextColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  /// Builds the Communities section
  Widget _buildCommunitiesSection() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.all(AppConstants.paddingM),
      padding: const EdgeInsets.all(AppConstants.paddingM),
      decoration: BoxDecoration(
        color: AppConstants.cardBackground,
        borderRadius: BorderRadius.circular(AppConstants.radiusM),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.groups,
                color: AppConstants.primaryPurple,
                size: AppConstants.iconM,
              ),
              const SizedBox(width: AppConstants.paddingS),
              Text(
                'Communities',
                style: AppConstants.headingSmall,
              ),
            ],
          ),
          const SizedBox(height: AppConstants.paddingM),
          
          if (_userCommunities.isNotEmpty) ...[
            ..._userCommunities.map((community) => _buildCommunityItem(community)),
          ] else ...[
            Container(
              padding: const EdgeInsets.all(AppConstants.paddingM),
              decoration: BoxDecoration(
                color: AppConstants.surfaceColor,
                borderRadius: BorderRadius.circular(AppConstants.radiusS),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.group_off,
                    color: AppConstants.lightTextColor,
                    size: AppConstants.iconM,
                  ),
                  const SizedBox(width: AppConstants.paddingS),
                  Expanded(
                    child: Text(
                      'Not a member of any communities yet',
                      style: AppConstants.bodyMedium.copyWith(
                        color: AppConstants.lightTextColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  /// Builds the Send Message button for non-current users
  Widget _buildSendMessageButton() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: AppConstants.paddingM),
      child: ElevatedButton.icon(
        onPressed: _sendMessage,
        icon: const Icon(Icons.message),
        label: const Text('Send Message'),
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: AppConstants.paddingM),
        ),
      ),
    );
  }

  /// Builds a genre chip
  Widget _buildGenreChip(String genre) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppConstants.paddingS,
        vertical: AppConstants.paddingXS,
      ),
      decoration: BoxDecoration(
        color: AppConstants.lightPurple.withOpacity(0.2),
        borderRadius: BorderRadius.circular(AppConstants.radiusS),
        border: Border.all(
          color: AppConstants.lightPurple,
          width: 1,
        ),
      ),
      child: Text(
        genre,
        style: AppConstants.bodySmall.copyWith(
          color: AppConstants.primaryPurple,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  /// Builds the top artists list
  Widget _buildTopArtistsList() {
    return SizedBox(
      height: 100,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: _musicProfile!.topArtists.length,
        itemBuilder: (context, index) {
          final artist = _musicProfile!.topArtists[index];
          return _buildArtistItem(artist);
        },
      ),
    );
  }

  /// Builds an artist item with image and name
  Widget _buildArtistItem(SpotifyArtist artist) {
    return Container(
      width: 80,
      margin: const EdgeInsets.only(right: AppConstants.paddingS),
      child: Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppConstants.radiusS),
            child: CachedNetworkImage(
              imageUrl: artist.imageUrl ?? '',
              width: 60,
              height: 60,
              fit: BoxFit.cover,
              placeholder: (context, url) => Container(
                width: 60,
                height: 60,
                color: AppConstants.surfaceColor,
                child: const Icon(
                  Icons.music_note,
                  size: AppConstants.iconM,
                  color: AppConstants.lightTextColor,
                ),
              ),
              errorWidget: (context, url, error) => Container(
                width: 60,
                height: 60,
                color: AppConstants.surfaceColor,
                child: const Icon(
                  Icons.music_note,
                  size: AppConstants.iconM,
                  color: AppConstants.lightTextColor,
                ),
              ),
            ),
          ),
          const SizedBox(height: AppConstants.paddingXS),
          Text(
            artist.name,
            style: AppConstants.bodySmall,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  /// Builds the recent tracks list
  Widget _buildRecentTracksList() {
    return Column(
      children: _musicProfile!.recentTracks.take(5).map((track) {
        return _buildTrackItem(track);
      }).toList(),
    );
  }

  /// Builds a track item with album art, name, and artist
  Widget _buildTrackItem(SpotifyTrack track) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppConstants.paddingS),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppConstants.radiusS),
            child: CachedNetworkImage(
              imageUrl: track.albumArt ?? '',
              width: 50,
              height: 50,
              fit: BoxFit.cover,
              placeholder: (context, url) => Container(
                width: 50,
                height: 50,
                color: AppConstants.surfaceColor,
                child: const Icon(
                  Icons.music_note,
                  size: AppConstants.iconS,
                  color: AppConstants.lightTextColor,
                ),
              ),
              errorWidget: (context, url, error) => Container(
                width: 50,
                height: 50,
                color: AppConstants.surfaceColor,
                child: const Icon(
                  Icons.music_note,
                  size: AppConstants.iconS,
                  color: AppConstants.lightTextColor,
                ),
              ),
            ),
          ),
          const SizedBox(width: AppConstants.paddingS),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  track.name,
                  style: AppConstants.bodyMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: AppConstants.paddingXS),
                Text(
                  track.artistName,
                  style: AppConstants.bodySmall.copyWith(
                    color: AppConstants.secondaryTextColor,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Builds a community item
  Widget _buildCommunityItem(CommunityModel community) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppConstants.paddingS),
      padding: const EdgeInsets.all(AppConstants.paddingS),
      decoration: BoxDecoration(
        color: AppConstants.surfaceColor,
        borderRadius: BorderRadius.circular(AppConstants.radiusS),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppConstants.primaryPurple,
              borderRadius: BorderRadius.circular(AppConstants.radiusS),
            ),
            child: const Icon(
              Icons.groups,
              color: Colors.white,
              size: AppConstants.iconM,
            ),
          ),
          const SizedBox(width: AppConstants.paddingS),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  community.name,
                  style: AppConstants.bodyMedium.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: AppConstants.paddingXS),
                Row(
                  children: [
                    Text(
                      '${community.memberCount} members',
                      style: AppConstants.bodySmall.copyWith(
                        color: AppConstants.secondaryTextColor,
                      ),
                    ),
                    const SizedBox(width: AppConstants.paddingS),
                    Text(
                      '•',
                      style: AppConstants.bodySmall.copyWith(
                        color: AppConstants.secondaryTextColor,
                      ),
                    ),
                    const SizedBox(width: AppConstants.paddingS),
                    Expanded(
                      child: Text(
                        community.genres.join(', '),
                        style: AppConstants.bodySmall.copyWith(
                          color: AppConstants.secondaryTextColor,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}