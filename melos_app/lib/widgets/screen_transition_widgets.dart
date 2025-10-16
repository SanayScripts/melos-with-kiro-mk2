import 'package:flutter/material.dart';
import '../utils/animation_utils.dart';
import '../utils/constants.dart';

/// Wrapper widget for screen transitions with loading states
class ScreenTransition extends StatefulWidget {
  final Widget child;
  final bool isLoading;
  final String? loadingMessage;
  final Widget? loadingWidget;
  final Duration transitionDuration;
  final Curve curve;
  final PageTransitionType transitionType;

  const ScreenTransition({
    super.key,
    required this.child,
    this.isLoading = false,
    this.loadingMessage,
    this.loadingWidget,
    this.transitionDuration = const Duration(milliseconds: 600),
    this.curve = Curves.easeOutCubic,
    this.transitionType = PageTransitionType.fade,
  });

  @override
  State<ScreenTransition> createState() => _ScreenTransitionState();
}

class _ScreenTransitionState extends State<ScreenTransition>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: widget.transitionDuration,
      vsync: this,
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.isLoading) {
      return widget.loadingWidget ?? _buildDefaultLoadingWidget();
    }

    switch (widget.transitionType) {
      case PageTransitionType.fade:
        return AnimationUtils.fadeSlideIn(
          controller: _controller,
          curve: widget.curve,
          child: widget.child,
        );
      case PageTransitionType.slideFromBottom:
        return AnimationUtils.slideFromBottom(
          controller: _controller,
          curve: widget.curve,
          child: widget.child,
        );
      case PageTransitionType.slideFromRight:
        return AnimationUtils.slideFromRight(
          controller: _controller,
          curve: widget.curve,
          child: widget.child,
        );
      case PageTransitionType.fade:
        return AnimationUtils.fadeIn(
          controller: _controller,
          curve: widget.curve,
          child: widget.child,
        );
      case PageTransitionType.scale:
        return AnimationUtils.scaleIn(
          controller: _controller,
          curve: widget.curve,
          child: widget.child,
        );
      default:
        return widget.child;
    }
  }

  Widget _buildDefaultLoadingWidget() {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(
              color: AppConstants.primaryPurple,
            ),
            if (widget.loadingMessage != null) ...[
              const SizedBox(height: AppConstants.paddingL),
              Text(
                widget.loadingMessage!,
                style: AppConstants.bodyMedium.copyWith(
                  color: AppConstants.secondaryTextColor,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Animated list widget with staggered item animations
class AnimatedListView extends StatefulWidget {
  final List<Widget> children;
  final Duration animationDuration;
  final Duration staggerDelay;
  final Curve curve;
  final ScrollPhysics? physics;
  final EdgeInsetsGeometry? padding;
  final bool shrinkWrap;

  const AnimatedListView({
    super.key,
    required this.children,
    this.animationDuration = const Duration(milliseconds: 600),
    this.staggerDelay = const Duration(milliseconds: 100),
    this.curve = Curves.easeOutCubic,
    this.physics,
    this.padding,
    this.shrinkWrap = false,
  });

  @override
  State<AnimatedListView> createState() => _AnimatedListViewState();
}

class _AnimatedListViewState extends State<AnimatedListView>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: widget.animationDuration,
      vsync: this,
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      physics: widget.physics,
      padding: widget.padding,
      shrinkWrap: widget.shrinkWrap,
      itemCount: widget.children.length,
      itemBuilder: (context, index) {
        return AnimationUtils.staggeredListItem(
          controller: _controller,
          index: index,
          totalItems: widget.children.length,
          staggerDelay: widget.staggerDelay,
          curve: widget.curve,
          child: widget.children[index],
        );
      },
    );
  }
}

/// Animated grid widget with staggered item animations
class AnimatedGridView extends StatefulWidget {
  final List<Widget> children;
  final int crossAxisCount;
  final double crossAxisSpacing;
  final double mainAxisSpacing;
  final double childAspectRatio;
  final Duration animationDuration;
  final Duration staggerDelay;
  final Curve curve;
  final EdgeInsetsGeometry? padding;
  final bool shrinkWrap;

  const AnimatedGridView({
    super.key,
    required this.children,
    this.crossAxisCount = 2,
    this.crossAxisSpacing = 8.0,
    this.mainAxisSpacing = 8.0,
    this.childAspectRatio = 1.0,
    this.animationDuration = const Duration(milliseconds: 800),
    this.staggerDelay = const Duration(milliseconds: 50),
    this.curve = Curves.easeOutCubic,
    this.padding,
    this.shrinkWrap = false,
  });

  @override
  State<AnimatedGridView> createState() => _AnimatedGridViewState();
}

class _AnimatedGridViewState extends State<AnimatedGridView>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: widget.animationDuration,
      vsync: this,
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: widget.padding,
      shrinkWrap: widget.shrinkWrap,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: widget.crossAxisCount,
        crossAxisSpacing: widget.crossAxisSpacing,
        mainAxisSpacing: widget.mainAxisSpacing,
        childAspectRatio: widget.childAspectRatio,
      ),
      itemCount: widget.children.length,
      itemBuilder: (context, index) {
        return AnimationUtils.staggeredListItem(
          controller: _controller,
          index: index,
          totalItems: widget.children.length,
          staggerDelay: widget.staggerDelay,
          curve: widget.curve,
          child: widget.children[index],
        );
      },
    );
  }
}

/// Animated tab view with smooth transitions
class AnimatedTabView extends StatefulWidget {
  final List<Widget> tabs;
  final List<Widget> tabViews;
  final int initialIndex;
  final Function(int)? onTabChanged;
  final Duration transitionDuration;
  final Curve curve;

  const AnimatedTabView({
    super.key,
    required this.tabs,
    required this.tabViews,
    this.initialIndex = 0,
    this.onTabChanged,
    this.transitionDuration = const Duration(milliseconds: 300),
    this.curve = Curves.easeInOut,
  });

  @override
  State<AnimatedTabView> createState() => _AnimatedTabViewState();
}

class _AnimatedTabViewState extends State<AnimatedTabView>
    with TickerProviderStateMixin {
  late TabController _tabController;
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: widget.tabs.length,
      initialIndex: widget.initialIndex,
      vsync: this,
    );
    _animationController = AnimationController(
      duration: widget.transitionDuration,
      vsync: this,
    );

    _tabController.addListener(() {
      if (_tabController.indexIsChanging) {
        _animationController.forward(from: 0);
        widget.onTabChanged?.call(_tabController.index);
      }
    });

    _animationController.forward();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TabBar(
          controller: _tabController,
          tabs: widget.tabs,
          indicatorColor: AppConstants.primaryPurple,
          labelColor: AppConstants.primaryPurple,
          unselectedLabelColor: AppConstants.secondaryTextColor,
        ),
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: widget.tabViews.map((view) {
              return AnimationUtils.fadeSlideIn(
                controller: _animationController,
                curve: widget.curve,
                child: view,
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}

/// Animated bottom sheet with smooth transitions
class AnimatedBottomSheet extends StatefulWidget {
  final Widget child;
  final bool isVisible;
  final VoidCallback? onDismiss;
  final Duration animationDuration;
  final Curve curve;
  final double? height;
  final BorderRadius? borderRadius;

  const AnimatedBottomSheet({
    super.key,
    required this.child,
    required this.isVisible,
    this.onDismiss,
    this.animationDuration = const Duration(milliseconds: 300),
    this.curve = Curves.easeOutCubic,
    this.height,
    this.borderRadius,
  });

  @override
  State<AnimatedBottomSheet> createState() => _AnimatedBottomSheetState();
}

class _AnimatedBottomSheetState extends State<AnimatedBottomSheet>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: widget.animationDuration,
      vsync: this,
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 1),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: widget.curve,
    ));

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 0.5,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: widget.curve,
    ));

    if (widget.isVisible) {
      _controller.forward();
    }
  }

  @override
  void didUpdateWidget(AnimatedBottomSheet oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isVisible != oldWidget.isVisible) {
      if (widget.isVisible) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.isVisible && _controller.isDismissed) {
      return const SizedBox.shrink();
    }

    return Stack(
      children: [
        // Backdrop
        GestureDetector(
          onTap: widget.onDismiss,
          child: AnimatedBuilder(
            animation: _fadeAnimation,
            builder: (context, child) {
              return Container(
                color: Colors.black.withOpacity(_fadeAnimation.value),
              );
            },
          ),
        ),
        
        // Bottom sheet
        Align(
          alignment: Alignment.bottomCenter,
          child: SlideTransition(
            position: _slideAnimation,
            child: Container(
              width: double.infinity,
              height: widget.height,
              decoration: BoxDecoration(
                color: Theme.of(context).scaffoldBackgroundColor,
                borderRadius: widget.borderRadius ?? 
                    const BorderRadius.only(
                      topLeft: Radius.circular(AppConstants.radiusL),
                      topRight: Radius.circular(AppConstants.radiusL),
                    ),
              ),
              child: widget.child,
            ),
          ),
        ),
      ],
    );
  }
}

/// Animated card with hover and tap effects
class AnimatedCard extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry? margin;
  final EdgeInsetsGeometry? padding;
  final BorderRadius? borderRadius;
  final Color? backgroundColor;
  final double elevation;
  final Duration animationDuration;

  const AnimatedCard({
    super.key,
    required this.child,
    this.onTap,
    this.margin,
    this.padding,
    this.borderRadius,
    this.backgroundColor,
    this.elevation = 2,
    this.animationDuration = const Duration(milliseconds: 200),
  });

  @override
  State<AnimatedCard> createState() => _AnimatedCardState();
}

class _AnimatedCardState extends State<AnimatedCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _elevationAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: widget.animationDuration,
      vsync: this,
    );

    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.98,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    ));

    _elevationAnimation = Tween<double>(
      begin: widget.elevation,
      end: widget.elevation + 2,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: Card(
            margin: widget.margin,
            elevation: _elevationAnimation.value,
            color: widget.backgroundColor,
            shape: RoundedRectangleBorder(
              borderRadius: widget.borderRadius ?? 
                  BorderRadius.circular(AppConstants.radiusM),
            ),
            child: InkWell(
              onTap: widget.onTap,
              onTapDown: (_) => _controller.forward(),
              onTapUp: (_) => _controller.reverse(),
              onTapCancel: () => _controller.reverse(),
              borderRadius: widget.borderRadius ?? 
                  BorderRadius.circular(AppConstants.radiusM),
              child: Padding(
                padding: widget.padding ?? 
                    const EdgeInsets.all(AppConstants.paddingM),
                child: widget.child,
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Extension for PageTransitionType enum
extension PageTransitionTypeExtension on PageTransitionType {
  static const fadeSlideIn = PageTransitionType.fade; // Custom type
}