import 'package:flutter/material.dart';
import '../utils/constants.dart';

/// Base skeleton widget with shimmer animation effect
class SkeletonWidget extends StatefulWidget {
  final double? width;
  final double? height;
  final BorderRadius? borderRadius;

  const SkeletonWidget({
    super.key,
    this.width,
    this.height,
    this.borderRadius,
  });

  @override
  State<SkeletonWidget> createState() => _SkeletonWidgetState();
}

class _SkeletonWidgetState extends State<SkeletonWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _animation = Tween<double>(
      begin: -1.0,
      end: 2.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
    _animationController.repeat();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: widget.borderRadius ?? 
                BorderRadius.circular(AppConstants.radiusS),
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [
                AppConstants.surfaceColor,
                AppConstants.surfaceColor.withOpacity(0.5),
                AppConstants.surfaceColor,
              ],
              stops: [
                (_animation.value - 1).clamp(0.0, 1.0),
                _animation.value.clamp(0.0, 1.0),
                (_animation.value + 1).clamp(0.0, 1.0),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Skeleton loading card for user profiles in the feed
class SkeletonUserCard extends StatelessWidget {
  const SkeletonUserCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: AppConstants.paddingM,
        vertical: AppConstants.paddingS,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Photo header skeleton
          SkeletonWidget(
            width: double.infinity,
            height: 300,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(AppConstants.radiusM),
              topRight: Radius.circular(AppConstants.radiusM),
            ),
          ),
          
          Padding(
            padding: const EdgeInsets.all(AppConstants.paddingM),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Name and location skeleton
                const SkeletonWidget(width: 150, height: 20),
                const SizedBox(height: AppConstants.paddingS),
                const SkeletonWidget(width: 100, height: 16),
                const SizedBox(height: AppConstants.paddingM),
                
                // Bio skeleton
                const SkeletonWidget(width: double.infinity, height: 16),
                const SizedBox(height: AppConstants.paddingXS),
                const SkeletonWidget(width: 200, height: 16),
                const SizedBox(height: AppConstants.paddingM),
                
                // Genre chips skeleton
                Row(
                  children: [
                    SkeletonWidget(
                      width: 60,
                      height: 24,
                      borderRadius: BorderRadius.circular(AppConstants.radiusS),
                    ),
                    const SizedBox(width: AppConstants.paddingS),
                    SkeletonWidget(
                      width: 80,
                      height: 24,
                      borderRadius: BorderRadius.circular(AppConstants.radiusS),
                    ),
                    const SizedBox(width: AppConstants.paddingS),
                    SkeletonWidget(
                      width: 70,
                      height: 24,
                      borderRadius: BorderRadius.circular(AppConstants.radiusS),
                    ),
                  ],
                ),
                const SizedBox(height: AppConstants.paddingM),
                
                // Artists section skeleton
                const SkeletonWidget(width: 80, height: 16),
                const SizedBox(height: AppConstants.paddingS),
                Row(
                  children: List.generate(3, (index) => 
                    Container(
                      margin: EdgeInsets.only(
                        right: index < 2 ? AppConstants.paddingS : 0,
                      ),
                      child: Column(
                        children: [
                          SkeletonWidget(
                            width: 40,
                            height: 40,
                            borderRadius: BorderRadius.circular(AppConstants.radiusS),
                          ),
                          const SizedBox(height: AppConstants.paddingXS),
                          const SkeletonWidget(width: 60, height: 12),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppConstants.paddingM),
                
                // Button skeleton
                SkeletonWidget(
                  width: double.infinity,
                  height: 48,
                  borderRadius: BorderRadius.circular(AppConstants.radiusM),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Skeleton loading card for communities
class SkeletonCommunityCard extends StatelessWidget {
  const SkeletonCommunityCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: AppConstants.paddingM,
        vertical: AppConstants.paddingS,
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.paddingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with name and member count
            Row(
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SkeletonWidget(width: 180, height: 20),
                      SizedBox(height: AppConstants.paddingXS),
                      SkeletonWidget(width: 100, height: 14),
                    ],
                  ),
                ),
                SkeletonWidget(
                  width: 60,
                  height: 32,
                  borderRadius: BorderRadius.circular(AppConstants.radiusS),
                ),
              ],
            ),
            const SizedBox(height: AppConstants.paddingM),
            
            // Genre chips
            Row(
              children: [
                SkeletonWidget(
                  width: 70,
                  height: 24,
                  borderRadius: BorderRadius.circular(AppConstants.radiusS),
                ),
                const SizedBox(width: AppConstants.paddingS),
                SkeletonWidget(
                  width: 80,
                  height: 24,
                  borderRadius: BorderRadius.circular(AppConstants.radiusS),
                ),
              ],
            ),
            const SizedBox(height: AppConstants.paddingM),
            
            // Description
            const SkeletonWidget(width: double.infinity, height: 16),
            const SizedBox(height: AppConstants.paddingXS),
            const SkeletonWidget(width: 250, height: 16),
            const SizedBox(height: AppConstants.paddingM),
            
            // Footer
            const Row(
              children: [
                SkeletonWidget(width: 80, height: 14),
                Spacer(),
                SkeletonWidget(width: 100, height: 14),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Skeleton loading for message bubbles
class SkeletonMessageBubble extends StatelessWidget {
  final bool isCurrentUser;

  const SkeletonMessageBubble({
    super.key,
    this.isCurrentUser = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(
        left: isCurrentUser ? 50 : AppConstants.paddingM,
        right: isCurrentUser ? AppConstants.paddingM : 50,
        bottom: AppConstants.paddingS,
      ),
      child: Column(
        crossAxisAlignment: isCurrentUser 
            ? CrossAxisAlignment.end 
            : CrossAxisAlignment.start,
        children: [
          SkeletonWidget(
            width: 200,
            height: 40,
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(AppConstants.radiusM),
              topRight: const Radius.circular(AppConstants.radiusM),
              bottomLeft: Radius.circular(
                isCurrentUser ? AppConstants.radiusM : AppConstants.paddingXS,
              ),
              bottomRight: Radius.circular(
                isCurrentUser ? AppConstants.paddingXS : AppConstants.radiusM,
              ),
            ),
          ),
          const SizedBox(height: AppConstants.paddingXS),
          SkeletonWidget(
            width: 60,
            height: 12,
            borderRadius: BorderRadius.circular(AppConstants.paddingXS),
          ),
        ],
      ),
    );
  }
}

/// Skeleton loading for conversation list items
class SkeletonConversationItem extends StatelessWidget {
  const SkeletonConversationItem({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppConstants.paddingM),
      child: Row(
        children: [
          // Profile photo skeleton
          SkeletonWidget(
            width: AppConstants.profileImageM,
            height: AppConstants.profileImageM,
            borderRadius: BorderRadius.circular(AppConstants.profileImageM / 2),
          ),
          const SizedBox(width: AppConstants.paddingM),
          
          // Content skeleton
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SkeletonWidget(width: 120, height: 16),
                SizedBox(height: AppConstants.paddingXS),
                SkeletonWidget(width: 200, height: 14),
              ],
            ),
          ),
          
          // Time skeleton
          const SkeletonWidget(width: 40, height: 12),
        ],
      ),
    );
  }
}

/// Skeleton loading for profile sections
class SkeletonProfileSection extends StatelessWidget {
  const SkeletonProfileSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppConstants.paddingM),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SkeletonWidget(width: 100, height: 18),
          const SizedBox(height: AppConstants.paddingM),
          const SkeletonWidget(width: double.infinity, height: 16),
          const SizedBox(height: AppConstants.paddingXS),
          const SkeletonWidget(width: 180, height: 16),
          const SizedBox(height: AppConstants.paddingM),
          
          // List items
          ...List.generate(3, (index) => 
            Container(
              margin: const EdgeInsets.only(bottom: AppConstants.paddingS),
              child: Row(
                children: [
                  SkeletonWidget(
                    width: 40,
                    height: 40,
                    borderRadius: BorderRadius.circular(AppConstants.radiusS),
                  ),
                  const SizedBox(width: AppConstants.paddingM),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SkeletonWidget(width: 150, height: 14),
                        SizedBox(height: AppConstants.paddingXS),
                        SkeletonWidget(width: 100, height: 12),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}