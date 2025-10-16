import 'package:flutter/material.dart';

/// Responsive layout widgets to prevent overflow issues
class ResponsiveLayoutWidgets {
  
  /// Safe column that prevents overflow by using Flexible widgets
  static Widget safeColumn({
    Key? key,
    MainAxisAlignment mainAxisAlignment = MainAxisAlignment.start,
    CrossAxisAlignment crossAxisAlignment = CrossAxisAlignment.center,
    MainAxisSize mainAxisSize = MainAxisSize.max,
    required List<Widget> children,
    EdgeInsets? padding,
  }) {
    return Container(
      padding: padding,
      child: Column(
        key: key,
        mainAxisAlignment: mainAxisAlignment,
        crossAxisAlignment: crossAxisAlignment,
        mainAxisSize: mainAxisSize,
        children: children.map((child) => Flexible(child: child)).toList(),
      ),
    );
  }

  /// Safe row that prevents overflow by using Flexible widgets
  static Widget safeRow({
    Key? key,
    MainAxisAlignment mainAxisAlignment = MainAxisAlignment.start,
    CrossAxisAlignment crossAxisAlignment = CrossAxisAlignment.center,
    MainAxisSize mainAxisSize = MainAxisSize.max,
    required List<Widget> children,
    EdgeInsets? padding,
  }) {
    return Container(
      padding: padding,
      child: Row(
        key: key,
        mainAxisAlignment: mainAxisAlignment,
        crossAxisAlignment: crossAxisAlignment,
        mainAxisSize: mainAxisSize,
        children: children.map((child) => Flexible(child: child)).toList(),
      ),
    );
  }

  /// Scrollable column that prevents overflow
  static Widget scrollableColumn({
    Key? key,
    MainAxisAlignment mainAxisAlignment = MainAxisAlignment.start,
    CrossAxisAlignment crossAxisAlignment = CrossAxisAlignment.center,
    required List<Widget> children,
    EdgeInsets? padding,
    ScrollPhysics? physics,
  }) {
    return SingleChildScrollView(
      key: key,
      physics: physics ?? const BouncingScrollPhysics(),
      padding: padding,
      child: Column(
        mainAxisAlignment: mainAxisAlignment,
        crossAxisAlignment: crossAxisAlignment,
        children: children,
      ),
    );
  }

  /// Responsive text that adjusts to available space
  static Widget responsiveText(
    String text, {
    TextStyle? style,
    TextAlign? textAlign,
    int? maxLines,
    TextOverflow overflow = TextOverflow.ellipsis,
    double? minFontSize,
    double? maxFontSize,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final defaultStyle = style ?? Theme.of(context).textTheme.bodyMedium!;
        double fontSize = defaultStyle.fontSize ?? 14.0;
        
        if (maxFontSize != null && fontSize > maxFontSize) {
          fontSize = maxFontSize;
        }
        if (minFontSize != null && fontSize < minFontSize) {
          fontSize = minFontSize;
        }
        
        return Text(
          text,
          style: defaultStyle.copyWith(fontSize: fontSize),
          textAlign: textAlign,
          maxLines: maxLines,
          overflow: overflow,
        );
      },
    );
  }

  /// Safe container that adjusts to screen size
  static Widget safeContainer({
    Key? key,
    Widget? child,
    EdgeInsets? padding,
    EdgeInsets? margin,
    Color? color,
    Decoration? decoration,
    double? width,
    double? height,
    double maxWidthFactor = 0.9,
    double maxHeightFactor = 0.9,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxWidth = constraints.maxWidth * maxWidthFactor;
        final maxHeight = constraints.maxHeight * maxHeightFactor;
        
        return Container(
          key: key,
          width: width != null ? (width > maxWidth ? maxWidth : width) : null,
          height: height != null ? (height > maxHeight ? maxHeight : height) : null,
          padding: padding,
          margin: margin,
          color: color,
          decoration: decoration,
          child: child,
        );
      },
    );
  }

  /// Responsive card that adjusts to screen size
  static Widget responsiveCard({
    Key? key,
    Widget? child,
    EdgeInsets? margin,
    EdgeInsets? padding,
    Color? color,
    double? elevation,
    ShapeBorder? shape,
    double maxWidthFactor = 0.95,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxWidth = constraints.maxWidth * maxWidthFactor;
        
        return Container(
          width: maxWidth,
          margin: margin ?? const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
          child: Card(
            key: key,
            color: color,
            elevation: elevation,
            shape: shape,
            child: Padding(
              padding: padding ?? const EdgeInsets.all(16.0),
              child: child,
            ),
          ),
        );
      },
    );
  }

  /// Safe list tile that prevents overflow
  static Widget safeListTile({
    Key? key,
    Widget? leading,
    Widget? title,
    Widget? subtitle,
    Widget? trailing,
    VoidCallback? onTap,
    EdgeInsets? contentPadding,
  }) {
    return ListTile(
      key: key,
      leading: leading,
      title: title != null ? Flexible(child: title) : null,
      subtitle: subtitle != null ? Flexible(child: subtitle) : null,
      trailing: trailing,
      onTap: onTap,
      contentPadding: contentPadding ?? const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
    );
  }

  /// Responsive grid that adjusts column count based on screen width
  static Widget responsiveGrid({
    Key? key,
    required List<Widget> children,
    double childAspectRatio = 1.0,
    double maxCrossAxisExtent = 200.0,
    double mainAxisSpacing = 8.0,
    double crossAxisSpacing = 8.0,
    EdgeInsets? padding,
    ScrollPhysics? physics,
  }) {
    return GridView.builder(
      key: key,
      padding: padding ?? const EdgeInsets.all(8.0),
      physics: physics ?? const BouncingScrollPhysics(),
      gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: maxCrossAxisExtent,
        childAspectRatio: childAspectRatio,
        mainAxisSpacing: mainAxisSpacing,
        crossAxisSpacing: crossAxisSpacing,
      ),
      itemCount: children.length,
      itemBuilder: (context, index) => children[index],
    );
  }

  /// Responsive bottom sheet that adjusts to content and screen size
  static Widget responsiveBottomSheet({
    Key? key,
    required Widget child,
    double maxHeightFactor = 0.9,
    EdgeInsets? padding,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxHeight = constraints.maxHeight * maxHeightFactor;
        
        return Container(
          key: key,
          constraints: BoxConstraints(
            maxHeight: maxHeight,
            maxWidth: constraints.maxWidth,
          ),
          padding: padding ?? const EdgeInsets.all(16.0),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20.0)),
          ),
          child: SingleChildScrollView(
            child: child,
          ),
        );
      },
    );
  }

  /// Safe expanded widget that prevents overflow in flex widgets
  static Widget safeExpanded({
    Key? key,
    int flex = 1,
    required Widget child,
  }) {
    return Expanded(
      key: key,
      flex: flex,
      child: LayoutBuilder(
        builder: (context, constraints) {
          return ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: constraints.maxWidth,
              maxHeight: constraints.maxHeight,
            ),
            child: child,
          );
        },
      ),
    );
  }

  /// Responsive dialog that adjusts to screen size
  static Widget responsiveDialog({
    Key? key,
    required Widget child,
    String? title,
    List<Widget>? actions,
    double maxWidthFactor = 0.9,
    double maxHeightFactor = 0.8,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxWidth = constraints.maxWidth * maxWidthFactor;
        final maxHeight = constraints.maxHeight * maxHeightFactor;
        
        return AlertDialog(
          key: key,
          title: title != null ? Text(title) : null,
          content: Container(
            constraints: BoxConstraints(
              maxWidth: maxWidth,
              maxHeight: maxHeight,
            ),
            child: SingleChildScrollView(child: child),
          ),
          actions: actions,
        );
      },
    );
  }
}

/// Mixin for widgets that need responsive behavior
mixin ResponsiveWidgetMixin<T extends StatefulWidget> on State<T> {
  
  /// Get screen size
  Size get screenSize => MediaQuery.of(context).size;
  
  /// Check if screen is small (phone)
  bool get isSmallScreen => screenSize.width < 600;
  
  /// Check if screen is medium (tablet)
  bool get isMediumScreen => screenSize.width >= 600 && screenSize.width < 1200;
  
  /// Check if screen is large (desktop)
  bool get isLargeScreen => screenSize.width >= 1200;
  
  /// Get responsive padding based on screen size
  EdgeInsets get responsivePadding {
    if (isSmallScreen) {
      return const EdgeInsets.all(8.0);
    } else if (isMediumScreen) {
      return const EdgeInsets.all(16.0);
    } else {
      return const EdgeInsets.all(24.0);
    }
  }
  
  /// Get responsive margin based on screen size
  EdgeInsets get responsiveMargin {
    if (isSmallScreen) {
      return const EdgeInsets.all(4.0);
    } else if (isMediumScreen) {
      return const EdgeInsets.all(8.0);
    } else {
      return const EdgeInsets.all(12.0);
    }
  }
  
  /// Get responsive font size
  double getResponsiveFontSize(double baseFontSize) {
    if (isSmallScreen) {
      return baseFontSize * 0.9;
    } else if (isMediumScreen) {
      return baseFontSize;
    } else {
      return baseFontSize * 1.1;
    }
  }
}