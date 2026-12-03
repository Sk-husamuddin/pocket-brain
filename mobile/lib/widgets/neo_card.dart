import 'package:flutter/material.dart';
import '../theme/neo_comic_theme.dart';

/// Neo-Comic style card with hard shadows and ink borders
class NeoCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final Color? backgroundColor;
  final Color? borderColor;
  final List<BoxShadow>? shadows;
  final BorderRadius? borderRadius;
  final VoidCallback? onTap;
  final bool isPressed;
  final Widget? accentTop; // Category accent indicator
  
  const NeoCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.backgroundColor,
    this.borderColor,
    this.shadows,
    this.borderRadius,
    this.onTap,
    this.isPressed = false,
    this.accentTop,
  });
  
  @override
  Widget build(BuildContext context) {
    final theme = context.neoComic;
    final bgColor = backgroundColor ?? Colors.white;
    final bColor = borderColor ?? theme.inkBlack;
    final radius = borderRadius ?? theme.borderRadiusLg;
    final boxShadows = isPressed 
        ? NeoComicTheme.elevationPressed 
        : (shadows ?? NeoComicTheme.elevation1);
    final cardMargin = margin ?? EdgeInsets.symmetric(
      horizontal: NeoComicTheme.margin, 
      vertical: NeoComicTheme.spaceSm,
    );
    final cardPadding = padding ?? EdgeInsets.all(NeoComicTheme.spaceMd);
    
    Widget card = Container(
      margin: cardMargin,
      padding: cardPadding,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: radius,
        border: Border.all(color: bColor, width: 2.5),
        boxShadow: boxShadows,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (accentTop != null) ...[
            accentTop!,
            SizedBox(height: NeoComicTheme.spaceSm),
          ],
          child,
        ],
      ),
    );
    
    if (onTap != null) {
      return GestureDetector(
        onTapDown: (_) {},
        onTapUp: (_) => onTap!(),
        onTapCancel: () {},
        child: card,
      );
    }
    
    return card;
  }
}

/// Category accent indicator for NeoCard
class NeoCardAccent extends StatelessWidget {
  final String category; // ideas, tasks, people, things, system
  final double height;
  final double borderRadius;
  
  const NeoCardAccent({
    super.key,
    required this.category,
    this.height = 6,
    this.borderRadius = 8,
  });
  
  @override
  Widget build(BuildContext context) {
    final theme = context.neoComic;
    return Container(
      width: double.infinity,
      height: height,
      decoration: BoxDecoration(
        color: theme.categoryColor(category),
        borderRadius: BorderRadius.circular(borderRadius),
      ),
    );
  }
}

/// NeoCard with categorical top accent
class CategorizedNeoCard extends StatelessWidget {
  final Widget child;
  final String category;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final Color? backgroundColor;
  final VoidCallback? onTap;
  final bool isPressed;
  
  const CategorizedNeoCard({
    super.key,
    required this.child,
    required this.category,
    this.padding,
    this.margin,
    this.backgroundColor,
    this.onTap,
    this.isPressed = false,
  });
  
  @override
  Widget build(BuildContext context) {
    final theme = context.neoComic;
    return NeoCard(
      padding: padding,
      margin: margin,
      backgroundColor: backgroundColor,
      onTap: onTap,
      isPressed: isPressed,
      accentTop: NeoCardAccent(category: category),
      child: child,
    );
  }
}