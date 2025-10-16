import 'package:flutter/material.dart';
import '../models/community_model.dart';
import '../utils/constants.dart';
import '../utils/helpers.dart';

/// A card widget that displays community information with member count and genre display
class CommunityCard extends StatelessWidget {
  final CommunityModel community;
  final VoidCallback? onTap;
  final VoidCallback? onJoin;
  final bool isJoined;
  final bool showJoinButton;

  const CommunityCard({
    super.key,
    required this.community,
    this.onTap,
    this.onJoin,
    this.isJoined = false,
    this.showJoinButton = true,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: AppConstants.paddingM,
        vertical: AppConstants.paddingS,
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppConstants.radiusM),
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.paddingM),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              const SizedBox(height: AppConstants.paddingS),
              _buildGenres(),
              const SizedBox(height: AppConstants.paddingS),
              _buildDescription(),
              const SizedBox(height: AppConstants.paddingM),
              _buildFooter(),
            ],
          ),
        ),
      ),
    );
  }

  /// Builds the header with community name and member count
  Widget _buildHeader() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                community.name,
                style: AppConstants.headingSmall,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: AppConstants.paddingXS),
              Row(
                children: [
                  const Icon(
                    Icons.people,
                    size: AppConstants.iconS,
                    color: AppConstants.lightTextColor,
                  ),
                  const SizedBox(width: AppConstants.paddingXS),
                  Text(
                    '${community.memberCount} ${community.memberCount == 1 ? 'member' : 'members'}',
                    style: AppConstants.caption,
                  ),
                ],
              ),
            ],
          ),
        ),
        if (showJoinButton) _buildJoinButton(),
      ],
    );
  }

  /// Builds the genre tags section
  Widget _buildGenres() {
    return Wrap(
      spacing: AppConstants.paddingS,
      runSpacing: AppConstants.paddingXS,
      children: community.genres.map((genre) => _buildGenreChip(genre)).toList(),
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
        color: AppConstants.primaryPurple.withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppConstants.radiusS),
        border: Border.all(
          color: AppConstants.primaryPurple.withOpacity(0.3),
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

  /// Builds the description section
  Widget _buildDescription() {
    return Text(
      community.description,
      style: AppConstants.bodyMedium,
      maxLines: 3,
      overflow: TextOverflow.ellipsis,
    );
  }

  /// Builds the footer with location and creation date
  Widget _buildFooter() {
    return Row(
      children: [
        Icon(
          Icons.location_on,
          size: AppConstants.iconS,
          color: AppConstants.lightTextColor,
        ),
        const SizedBox(width: AppConstants.paddingXS),
        Text(
          community.city,
          style: AppConstants.caption,
        ),
        const Spacer(),
        Text(
          'Created ${AppHelpers.formatJoinDate(community.createdAt)}',
          style: AppConstants.caption,
        ),
      ],
    );
  }

  /// Builds the join/joined button
  Widget _buildJoinButton() {
    if (isJoined) {
      return Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppConstants.paddingM,
          vertical: AppConstants.paddingS,
        ),
        decoration: BoxDecoration(
          color: AppConstants.successColor.withOpacity(0.1),
          borderRadius: BorderRadius.circular(AppConstants.radiusS),
          border: Border.all(
            color: AppConstants.successColor,
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.check,
              size: AppConstants.iconS,
              color: AppConstants.successColor,
            ),
            const SizedBox(width: AppConstants.paddingXS),
            Text(
              'Joined',
              style: AppConstants.bodySmall.copyWith(
                color: AppConstants.successColor,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      );
    }

    return OutlinedButton(
      onPressed: onJoin,
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(
          horizontal: AppConstants.paddingM,
          vertical: AppConstants.paddingS,
        ),
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      child: const Text('Join'),
    );
  }
}

/// A compact version of the community card for use in lists or grids
class CommunityCardCompact extends StatelessWidget {
  final CommunityModel community;
  final VoidCallback? onTap;

  const CommunityCardCompact({
    super.key,
    required this.community,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: AppConstants.paddingS,
        vertical: AppConstants.paddingXS,
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppConstants.radiusM),
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.paddingM),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                community.name,
                style: AppConstants.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: AppConstants.paddingXS),
              Text(
                '${community.memberCount} members',
                style: AppConstants.caption,
              ),
              const SizedBox(height: AppConstants.paddingS),
              Wrap(
                spacing: AppConstants.paddingXS,
                children: community.genres.take(2).map((genre) => 
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppConstants.paddingXS,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppConstants.primaryPurple.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(AppConstants.paddingXS),
                    ),
                    child: Text(
                      genre,
                      style: AppConstants.bodySmall.copyWith(
                        fontSize: 10,
                        color: AppConstants.primaryPurple,
                      ),
                    ),
                  ),
                ).toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}