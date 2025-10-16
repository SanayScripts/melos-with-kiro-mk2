import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../models/spotify_models.dart';
import '../utils/constants.dart';
import '../utils/date_utils.dart';
import 'optimized_image_widgets.dart';
import 'responsive_layout_widgets.dart';

/// A Hinge-style user card widget that displays user profile information
/// with a photo-forward design and music preferences
class UserCard extends StatelessWidget {
  final UserModel user;
  final List<SpotifyArtist>? topArtists;
  final int? matchPercentage;
  final VoidCallback? onTap;
  final VoidCallback? onViewProfile;

  const UserCard({
    super.key,
    required this.user,
    this.topArtists,
    this.matchPercentage,
    this.onTap,
    this.onViewProfile,
  });

  @override
  Widget build(BuildContext context) {
    return ResponsiveLayoutWidgets.responsiveCard(
      margin: const EdgeInsets.symmetric(
        horizontal: AppConstants.paddingM,
        vertical: AppConstants.paddingS,
      ),
      padding: EdgeInsets.zero,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppConstants.radiusM),
        child: ResponsiveLayoutWidgets.safeColumn(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildPhotoHeader(),
            _buildUserInfo(),
            _buildMusicSection(),
          ],
        ),
      ),
    );
  }

  /// Builds the photo header with gradient overlay and match percentage
  Widget _buildPhotoHeader() {
    return Container(
      height: 300,
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(AppConstants.radiusM),
          topRight: Radius.circular(AppConstants.radiusM),
        ),
      ),
      child: Stack(
        children: [
          // Profile photo
          OptimizedCardImage(
            imageUrl: user.profilePhotoUrl,
            width: double.infinity,
            height: 300,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(AppConstants.radiusM),
              topRight: Radius.circular(AppConstants.radiusM),
            ),
            fit: BoxFit.cover,
          ),
          
          // Gradient overlay
          Container(
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(AppConstants.radiusM),
                topRight: Radius.circular(AppConstants.radiusM),
              ),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.transparent,
                  Colors.black.withOpacity(0.7),
                ],
                stops: const [0.5, 1.0],
              ),
            ),
          ),
          
          // Match percentage badge
          if (matchPercentage != null)
            Positioned(
              top: AppConstants.paddingM,
              right: AppConstants.paddingM,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppConstants.paddingS,
                  vertical: AppConstants.paddingXS,
                ),
                decoration: BoxDecoration(
                  color: AppConstants.primaryPurple,
                  borderRadius: BorderRadius.circular(AppConstants.radiusS),
                ),
                child: Text(
                  '${matchPercentage!}% match',
                  style: AppConstants.bodySmall.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          
          // User name and city overlay
          Positioned(
            bottom: AppConstants.paddingM,
            left: AppConstants.paddingM,
            right: AppConstants.paddingM,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.displayName,
                  style: AppConstants.headingMedium.copyWith(
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: AppConstants.paddingXS),
                Row(
                  children: [
                    const Icon(
                      Icons.location_on,
                      size: AppConstants.iconS,
                      color: Colors.white70,
                    ),
                    const SizedBox(width: AppConstants.paddingXS),
                    Text(
                      user.city,
                      style: AppConstants.bodyMedium.copyWith(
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
    );
  }

  /// Builds the user information section with bio and join date
  Widget _buildUserInfo() {
    return Padding(
      padding: const EdgeInsets.all(AppConstants.paddingM),
      child: ResponsiveLayoutWidgets.safeColumn(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (user.bio.isNotEmpty) ...[
            ResponsiveLayoutWidgets.responsiveText(
              user.bio,
              style: AppConstants.bodyMedium,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: AppConstants.paddingS),
          ],
          ResponsiveLayoutWidgets.responsiveText(
            AppDateUtils.formatJoinDate(user.createdAt),
            style: AppConstants.caption,
          ),
        ],
      ),
    );
  }

  /// Builds the music section with genres and top artists
  Widget _buildMusicSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppConstants.paddingM),
      child: ResponsiveLayoutWidgets.safeColumn(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Genre tags
          ResponsiveLayoutWidgets.safeContainer(
            child: Wrap(
              spacing: AppConstants.paddingS,
              runSpacing: AppConstants.paddingXS,
              children: user.genres.map((genre) => _buildGenreChip(genre)).toList(),
            ),
          ),
          
          // Top artists section
          if (topArtists != null && topArtists!.isNotEmpty) ...[
            const SizedBox(height: AppConstants.paddingM),
            Text(
              'Top Artists',
              style: AppConstants.label,
            ),
            const SizedBox(height: AppConstants.paddingS),
            SizedBox(
              height: 60,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: topArtists!.take(3).length,
                itemBuilder: (context, index) {
                  final artist = topArtists![index];
                  return _buildArtistItem(artist);
                },
              ),
            ),
          ],
        ],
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

  /// Builds an artist item with image and name
  Widget _buildArtistItem(SpotifyArtist artist) {
    return Container(
      width: 120,
      margin: const EdgeInsets.only(right: AppConstants.paddingS),
      child: Column(
        children: [
          OptimizedCardImage(
            imageUrl: artist.imageUrl,
            width: 40,
            height: 40,
            borderRadius: BorderRadius.circular(AppConstants.radiusS),
            fit: BoxFit.cover,
          ),
          const SizedBox(height: AppConstants.paddingXS),
          Text(
            artist.name,
            style: AppConstants.bodySmall,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }


}