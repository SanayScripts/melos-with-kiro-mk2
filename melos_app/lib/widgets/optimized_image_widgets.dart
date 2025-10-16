import 'package:flutter/material.dart';
import '../services/image_cache_service.dart';
import '../utils/constants.dart';

/// Optimized profile image widget with caching and lazy loading
class OptimizedProfileImage extends StatelessWidget {
  final String? imageUrl;
  final double radius;
  final Widget? placeholder;
  final Widget? errorWidget;

  const OptimizedProfileImage({
    super.key,
    required this.imageUrl,
    required this.radius,
    this.placeholder,
    this.errorWidget,
  });

  @override
  Widget build(BuildContext context) {
    if (imageUrl == null || imageUrl!.isEmpty) {
      return _buildDefaultAvatar();
    }

    return ImageCacheService.getCircularCachedImage(
      imageUrl: imageUrl!,
      radius: radius,
      placeholder: placeholder ?? _buildPlaceholder(),
      errorWidget: errorWidget ?? _buildDefaultAvatar(),
    );
  }

  Widget _buildDefaultAvatar() {
    return Container(
      width: radius * 2,
      height: radius * 2,
      decoration: BoxDecoration(
        color: AppConstants.primaryPurple.withOpacity(0.1),
        shape: BoxShape.circle,
      ),
      child: Icon(
        Icons.person,
        size: radius,
        color: AppConstants.primaryPurple,
      ),
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      width: radius * 2,
      height: radius * 2,
      decoration: BoxDecoration(
        color: Colors.grey[300],
        shape: BoxShape.circle,
      ),
      child: const Center(
        child: SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            valueColor: AlwaysStoppedAnimation<Color>(Colors.grey),
          ),
        ),
      ),
    );
  }
}

/// Optimized card image widget for user cards and community cards
class OptimizedCardImage extends StatelessWidget {
  final String? imageUrl;
  final double width;
  final double height;
  final BorderRadius? borderRadius;
  final BoxFit fit;

  const OptimizedCardImage({
    super.key,
    required this.imageUrl,
    required this.width,
    required this.height,
    this.borderRadius,
    this.fit = BoxFit.cover,
  });

  @override
  Widget build(BuildContext context) {
    if (imageUrl == null || imageUrl!.isEmpty) {
      return _buildDefaultImage();
    }

    return ImageCacheService.getCachedNetworkImage(
      imageUrl: imageUrl!,
      width: width,
      height: height,
      fit: fit,
      borderRadius: borderRadius,
      placeholder: _buildPlaceholder(),
      errorWidget: _buildDefaultImage(),
    );
  }

  Widget _buildDefaultImage() {
    Widget container = Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppConstants.primaryPurple.withOpacity(0.1),
        borderRadius: borderRadius,
      ),
      child: Icon(
        Icons.image,
        size: width * 0.3,
        color: AppConstants.primaryPurple.withOpacity(0.5),
      ),
    );

    if (borderRadius != null) {
      return ClipRRect(
        borderRadius: borderRadius!,
        child: container,
      );
    }

    return container;
  }

  Widget _buildPlaceholder() {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.grey[300],
        borderRadius: borderRadius,
      ),
      child: const Center(
        child: CircularProgressIndicator(
          strokeWidth: 2,
          valueColor: AlwaysStoppedAnimation<Color>(Colors.grey),
        ),
      ),
    );
  }
}

/// Lazy loading list view for image-heavy content
class LazyImageListView extends StatefulWidget {
  final List<Widget> children;
  final ScrollController? controller;
  final EdgeInsetsGeometry? padding;
  final bool shrinkWrap;
  final ScrollPhysics? physics;

  const LazyImageListView({
    super.key,
    required this.children,
    this.controller,
    this.padding,
    this.shrinkWrap = false,
    this.physics,
  });

  @override
  State<LazyImageListView> createState() => _LazyImageListViewState();
}

class _LazyImageListViewState extends State<LazyImageListView> {
  late ScrollController _scrollController;
  final Set<int> _visibleItems = {};

  @override
  void initState() {
    super.initState();
    _scrollController = widget.controller ?? ScrollController();
    _scrollController.addListener(_onScroll);
    
    // Initial load of visible items
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _updateVisibleItems();
    });
  }

  @override
  void dispose() {
    if (widget.controller == null) {
      _scrollController.dispose();
    } else {
      _scrollController.removeListener(_onScroll);
    }
    super.dispose();
  }

  void _onScroll() {
    _updateVisibleItems();
  }

  void _updateVisibleItems() {
    if (!mounted) return;

    final RenderBox? renderBox = context.findRenderObject() as RenderBox?;
    if (renderBox == null) return;

    final viewportHeight = renderBox.size.height;
    final scrollOffset = _scrollController.offset;

    // Estimate item height (you might want to make this configurable)
    const estimatedItemHeight = 200.0;
    final startIndex = (scrollOffset / estimatedItemHeight).floor().clamp(0, widget.children.length - 1);
    final endIndex = ((scrollOffset + viewportHeight) / estimatedItemHeight).ceil().clamp(0, widget.children.length - 1);

    setState(() {
      _visibleItems.clear();
      for (int i = startIndex; i <= endIndex; i++) {
        _visibleItems.add(i);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      controller: _scrollController,
      padding: widget.padding,
      shrinkWrap: widget.shrinkWrap,
      physics: widget.physics,
      itemCount: widget.children.length,
      itemBuilder: (context, index) {
        // Only render visible items, show placeholder for others
        if (_visibleItems.contains(index)) {
          return widget.children[index];
        } else {
          return const SizedBox(
            height: 200, // Estimated item height
            child: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }
      },
    );
  }
}

/// Image placeholder widget for consistent loading states
class ImagePlaceholder extends StatelessWidget {
  final double width;
  final double height;
  final BorderRadius? borderRadius;
  final bool isCircular;

  const ImagePlaceholder({
    super.key,
    required this.width,
    required this.height,
    this.borderRadius,
    this.isCircular = false,
  });

  @override
  Widget build(BuildContext context) {
    Widget placeholder = Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.grey[300],
        borderRadius: isCircular ? null : borderRadius,
        shape: isCircular ? BoxShape.circle : BoxShape.rectangle,
      ),
      child: const Center(
        child: CircularProgressIndicator(
          strokeWidth: 2,
          valueColor: AlwaysStoppedAnimation<Color>(Colors.grey),
        ),
      ),
    );

    if (!isCircular && borderRadius != null) {
      return ClipRRect(
        borderRadius: borderRadius!,
        child: placeholder,
      );
    }

    return placeholder;
  }
}

/// Image error widget for consistent error states
class ImageErrorWidget extends StatelessWidget {
  final double width;
  final double height;
  final BorderRadius? borderRadius;
  final bool isCircular;
  final VoidCallback? onRetry;

  const ImageErrorWidget({
    super.key,
    required this.width,
    required this.height,
    this.borderRadius,
    this.isCircular = false,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    Widget errorWidget = Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.grey[300],
        borderRadius: isCircular ? null : borderRadius,
        shape: isCircular ? BoxShape.circle : BoxShape.rectangle,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            isCircular ? Icons.person : Icons.broken_image,
            color: Colors.grey[600],
            size: width * 0.3,
          ),
          if (onRetry != null) ...[
            const SizedBox(height: 8),
            TextButton(
              onPressed: onRetry,
              child: const Text('Retry'),
            ),
          ],
        ],
      ),
    );

    if (!isCircular && borderRadius != null) {
      return ClipRRect(
        borderRadius: borderRadius!,
        child: errorWidget,
      );
    }

    return errorWidget;
  }
}