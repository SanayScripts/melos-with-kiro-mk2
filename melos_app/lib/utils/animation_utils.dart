import 'package:flutter/material.dart';

/// Utility class for common animations used throughout the app
class AnimationUtils {
  /// Slide transition from bottom
  static Widget slideFromBottom({
    required Widget child,
    required AnimationController controller,
    Duration delay = Duration.zero,
    Curve curve = Curves.easeOutCubic,
  }) {
    final animation = Tween<Offset>(
      begin: const Offset(0, 1),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: controller,
      curve: Interval(
        delay.inMilliseconds / controller.duration!.inMilliseconds,
        1.0,
        curve: curve,
      ),
    ));

    return SlideTransition(
      position: animation,
      child: child,
    );
  }

  /// Slide transition from right
  static Widget slideFromRight({
    required Widget child,
    required AnimationController controller,
    Duration delay = Duration.zero,
    Curve curve = Curves.easeOutCubic,
  }) {
    final animation = Tween<Offset>(
      begin: const Offset(1, 0),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: controller,
      curve: Interval(
        delay.inMilliseconds / controller.duration!.inMilliseconds,
        1.0,
        curve: curve,
      ),
    ));

    return SlideTransition(
      position: animation,
      child: child,
    );
  }

  /// Fade in animation
  static Widget fadeIn({
    required Widget child,
    required AnimationController controller,
    Duration delay = Duration.zero,
    Curve curve = Curves.easeIn,
  }) {
    final animation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: controller,
      curve: Interval(
        delay.inMilliseconds / controller.duration!.inMilliseconds,
        1.0,
        curve: curve,
      ),
    ));

    return FadeTransition(
      opacity: animation,
      child: child,
    );
  }

  /// Scale animation
  static Widget scaleIn({
    required Widget child,
    required AnimationController controller,
    Duration delay = Duration.zero,
    Curve curve = Curves.elasticOut,
    double beginScale = 0.0,
    double endScale = 1.0,
  }) {
    final animation = Tween<double>(
      begin: beginScale,
      end: endScale,
    ).animate(CurvedAnimation(
      parent: controller,
      curve: Interval(
        delay.inMilliseconds / controller.duration!.inMilliseconds,
        1.0,
        curve: curve,
      ),
    ));

    return ScaleTransition(
      scale: animation,
      child: child,
    );
  }

  /// Combined fade and slide animation
  static Widget fadeSlideIn({
    required Widget child,
    required AnimationController controller,
    Duration delay = Duration.zero,
    Offset beginOffset = const Offset(0, 0.3),
    Curve curve = Curves.easeOutCubic,
  }) {
    final slideAnimation = Tween<Offset>(
      begin: beginOffset,
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: controller,
      curve: Interval(
        delay.inMilliseconds / controller.duration!.inMilliseconds,
        1.0,
        curve: curve,
      ),
    ));

    final fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: controller,
      curve: Interval(
        delay.inMilliseconds / controller.duration!.inMilliseconds,
        1.0,
        curve: curve,
      ),
    ));

    return SlideTransition(
      position: slideAnimation,
      child: FadeTransition(
        opacity: fadeAnimation,
        child: child,
      ),
    );
  }

  /// Staggered list animation
  static Widget staggeredListItem({
    required Widget child,
    required AnimationController controller,
    required int index,
    int totalItems = 10,
    Duration staggerDelay = const Duration(milliseconds: 100),
    Curve curve = Curves.easeOutCubic,
  }) {
    final delay = Duration(milliseconds: index * staggerDelay.inMilliseconds);
    final maxDelay = Duration(milliseconds: (totalItems - 1) * staggerDelay.inMilliseconds);
    
    return fadeSlideIn(
      child: child,
      controller: controller,
      delay: delay,
      curve: curve,
    );
  }

  /// Bounce animation
  static Widget bounceIn({
    required Widget child,
    required AnimationController controller,
    Duration delay = Duration.zero,
  }) {
    final animation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: controller,
      curve: Interval(
        delay.inMilliseconds / controller.duration!.inMilliseconds,
        1.0,
        curve: Curves.bounceOut,
      ),
    ));

    return ScaleTransition(
      scale: animation,
      child: child,
    );
  }

  /// Rotation animation
  static Widget rotateIn({
    required Widget child,
    required AnimationController controller,
    Duration delay = Duration.zero,
    double turns = 0.25,
  }) {
    final animation = Tween<double>(
      begin: turns,
      end: 0.0,
    ).animate(CurvedAnimation(
      parent: controller,
      curve: Interval(
        delay.inMilliseconds / controller.duration!.inMilliseconds,
        1.0,
        curve: Curves.easeOutBack,
      ),
    ));

    return RotationTransition(
      turns: animation,
      child: child,
    );
  }

  /// Page transition animation
  static PageRouteBuilder<T> createPageRoute<T>({
    required Widget page,
    PageTransitionType type = PageTransitionType.slideFromRight,
    Duration duration = const Duration(milliseconds: 300),
    Curve curve = Curves.easeInOut,
  }) {
    return PageRouteBuilder<T>(
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionDuration: duration,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        switch (type) {
          case PageTransitionType.slideFromRight:
            return SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(1.0, 0.0),
                end: Offset.zero,
              ).animate(CurvedAnimation(parent: animation, curve: curve)),
              child: child,
            );
          case PageTransitionType.slideFromBottom:
            return SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0.0, 1.0),
                end: Offset.zero,
              ).animate(CurvedAnimation(parent: animation, curve: curve)),
              child: child,
            );
          case PageTransitionType.fade:
            return FadeTransition(
              opacity: animation,
              child: child,
            );
          case PageTransitionType.scale:
            return ScaleTransition(
              scale: Tween<double>(
                begin: 0.0,
                end: 1.0,
              ).animate(CurvedAnimation(parent: animation, curve: curve)),
              child: child,
            );
          case PageTransitionType.rotation:
            return RotationTransition(
              turns: Tween<double>(
                begin: 0.25,
                end: 0.0,
              ).animate(CurvedAnimation(parent: animation, curve: curve)),
              child: FadeTransition(
                opacity: animation,
                child: child,
              ),
            );
        }
      },
    );
  }

  /// Success animation (checkmark)
  static Widget successAnimation({
    required AnimationController controller,
    Color color = Colors.green,
    double size = 60,
  }) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        return Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            shape: BoxShape.circle,
            border: Border.all(
              color: color,
              width: 2,
            ),
          ),
          child: ScaleTransition(
            scale: Tween<double>(
              begin: 0.0,
              end: 1.0,
            ).animate(CurvedAnimation(
              parent: controller,
              curve: Curves.elasticOut,
            )),
            child: Icon(
              Icons.check,
              color: color,
              size: size * 0.5,
            ),
          ),
        );
      },
    );
  }

  /// Error animation (X mark)
  static Widget errorAnimation({
    required AnimationController controller,
    Color color = Colors.red,
    double size = 60,
  }) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        return Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            shape: BoxShape.circle,
            border: Border.all(
              color: color,
              width: 2,
            ),
          ),
          child: ScaleTransition(
            scale: Tween<double>(
              begin: 0.0,
              end: 1.0,
            ).animate(CurvedAnimation(
              parent: controller,
              curve: Curves.elasticOut,
            )),
            child: Icon(
              Icons.close,
              color: color,
              size: size * 0.5,
            ),
          ),
        );
      },
    );
  }

  /// Shimmer effect for loading states
  static Widget shimmerEffect({
    required Widget child,
    required AnimationController controller,
    Color baseColor = const Color(0xFFE0E0E0),
    Color highlightColor = const Color(0xFFF5F5F5),
  }) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        return ShaderMask(
          blendMode: BlendMode.srcATop,
          shaderCallback: (bounds) {
            return LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                baseColor,
                highlightColor,
                baseColor,
              ],
              stops: [
                controller.value - 0.3,
                controller.value,
                controller.value + 0.3,
              ].map((stop) => stop.clamp(0.0, 1.0)).toList(),
            ).createShader(bounds);
          },
          child: child,
        );
      },
    );
  }
}

/// Enum for different page transition types
enum PageTransitionType {
  slideFromRight,
  slideFromBottom,
  fade,
  scale,
  rotation,
}

/// Mixin for easy animation management in StatefulWidgets
mixin AnimationMixin<T extends StatefulWidget> on State<T>, TickerProviderStateMixin<T> {
  late AnimationController _primaryController;
  late AnimationController _secondaryController;

  @override
  void initState() {
    super.initState();
    _primaryController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _secondaryController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
  }

  @override
  void dispose() {
    _primaryController.dispose();
    _secondaryController.dispose();
    super.dispose();
  }

  AnimationController get primaryController => _primaryController;
  AnimationController get secondaryController => _secondaryController;

  void startPrimaryAnimation() => _primaryController.forward();
  void resetPrimaryAnimation() => _primaryController.reset();
  void reversePrimaryAnimation() => _primaryController.reverse();

  void startSecondaryAnimation() => _secondaryController.forward();
  void resetSecondaryAnimation() => _secondaryController.reset();
  void reverseSecondaryAnimation() => _secondaryController.reverse();
}

/// Custom curve for smooth material design animations
class MaterialCurve extends Curve {
  @override
  double transform(double t) {
    return Curves.fastOutSlowIn.transform(t);
  }
}

/// Custom curve for bounce effect
class BounceCurve extends Curve {
  @override
  double transform(double t) {
    if (t < 0.5) {
      return 2 * t * t;
    } else {
      return -1 + (4 - 2 * t) * t;
    }
  }
}