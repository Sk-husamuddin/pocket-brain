import 'package:flutter/material.dart';
import '../theme/neo_comic_theme.dart';

/// Neo-Comic style button with hard shadows and press animation
class NeoButton extends StatefulWidget {
  final String label;
  final VoidCallback? onPressed;
  final Color? backgroundColor;
  final Color? textColor;
  final Color? borderColor;
  final List<BoxShadow>? shadows;
  final EdgeInsetsGeometry? padding;
  final double? width;
  final double? height;
  final bool isLoading;
  final Widget? leadingIcon;
  final Widget? trailingIcon;
  final BorderRadius? borderRadius;
  
  const NeoButton({
    super.key,
    required this.label,
    this.onPressed,
    this.backgroundColor,
    this.textColor,
    this.borderColor,
    this.shadows,
    this.padding,
    this.width,
    this.height,
    this.isLoading = false,
    this.leadingIcon,
    this.trailingIcon,
    this.borderRadius,
  });
  
  /// Primary CTA button (Electric Lime or Electric Violet)
  factory NeoButton.primary({
    required String label,
    required VoidCallback? onPressed,
    bool isLoading = false,
    Widget? leadingIcon,
    Widget? trailingIcon,
    EdgeInsetsGeometry? padding,
  }) {
    return NeoButton(
      label: label,
      onPressed: onPressed,
      isLoading: isLoading,
      leadingIcon: leadingIcon,
      trailingIcon: trailingIcon,
      padding: padding,
      backgroundColor: const Color(0xFF10E896), // Electric Lime
      textColor: Colors.white,
      borderColor: const Color(0xFF1E1B4B),
      shadows: const [
        BoxShadow(
          color: Color(0xFF1E1B4B),
          offset: Offset(4, 4),
          blurRadius: 0,
        ),
      ],
    );
  }
  
  /// Secondary button (Violet)
  factory NeoButton.secondary({
    required String label,
    required VoidCallback? onPressed,
    bool isLoading = false,
    Widget? leadingIcon,
    Widget? trailingIcon,
    EdgeInsetsGeometry? padding,
  }) {
    return NeoButton(
      label: label,
      onPressed: onPressed,
      isLoading: isLoading,
      leadingIcon: leadingIcon,
      trailingIcon: trailingIcon,
      padding: padding,
      backgroundColor: const Color(0xFFA855F7), // Electric Violet
      textColor: Colors.white,
      borderColor: const Color(0xFF1E1B4B),
      shadows: const [
        BoxShadow(
          color: Color(0xFF1E1B4B),
          offset: Offset(4, 4),
          blurRadius: 0,
        ),
      ],
    );
  }
  
  /// Ghost/outline button (Cream background)
  factory NeoButton.ghost({
    required String label,
    required VoidCallback? onPressed,
    bool isLoading = false,
    Widget? leadingIcon,
    Widget? trailingIcon,
    EdgeInsetsGeometry? padding,
  }) {
    return NeoButton(
      label: label,
      onPressed: onPressed,
      isLoading: isLoading,
      leadingIcon: leadingIcon,
      trailingIcon: trailingIcon,
      padding: padding,
      backgroundColor: const Color(0xFFFFFDF5), // Canvas Cream
      textColor: const Color(0xFF1E1B4B),
      borderColor: const Color(0xFF1E1B4B),
      shadows: const [
        BoxShadow(
          color: Color(0xFF1E1B4B),
          offset: Offset(3, 3),
          blurRadius: 0,
        ),
      ],
    );
  }
  
  /// Destructive button (Bubblegum Pink)
  factory NeoButton.destructive({
    required String label,
    required VoidCallback? onPressed,
    bool isLoading = false,
    EdgeInsetsGeometry? padding,
  }) {
    return NeoButton(
      label: label,
      onPressed: onPressed,
      isLoading: isLoading,
      padding: padding,
      backgroundColor: const Color(0xFFFF5C8D),
      textColor: Colors.white,
      borderColor: const Color(0xFF1E1B4B),
      shadows: const [
        BoxShadow(
          color: Color(0xFF1E1B4B),
          offset: Offset(4, 4),
          blurRadius: 0,
        ),
      ],
    );
  }
  
  @override
  State<NeoButton> createState() => _NeoButtonState();
}

class _NeoButtonState extends State<NeoButton> with SingleTickerProviderStateMixin {
  late AnimationController _pressController;
  late Animation<Offset> _pressOffset;
  bool _isPressed = false;
  
  @override
  void initState() {
    super.initState();
    _pressController = AnimationController(
      duration: const Duration(milliseconds: 100),
      vsync: this,
    );
    _pressOffset = Tween<Offset>(
      begin: Offset.zero,
      end: const Offset(0.05, 0.05), // ~3px on 60dp button
    ).animate(CurvedAnimation(
      parent: _pressController,
      curve: Curves.easeOut,
    ));
  }
  
  @override
  void dispose() {
    _pressController.dispose();
    super.dispose();
  }
  
  void _handleTapDown(TapDownDetails details) {
    if (widget.onPressed != null && !widget.isLoading) {
      setState(() => _isPressed = true);
      _pressController.forward();
    }
  }
  
  void _handleTapUp(TapUpDetails details) {
    if (widget.onPressed != null && !widget.isLoading) {
      setState(() => _isPressed = false);
      _pressController.reverse();
      widget.onPressed!();
    }
  }
  
  void _handleTapCancel() {
    setState(() => _isPressed = false);
    _pressController.reverse();
  }
  
  @override
  Widget build(BuildContext context) {
    final theme = context.neoComic;
    final bgColor = widget.backgroundColor ?? theme.electricLime;
    final txtColor = widget.textColor ?? Colors.white;
    final bColor = widget.borderColor ?? theme.inkBlack;
    final radius = widget.borderRadius ?? theme.borderRadiusMd;
    final boxShadows = _isPressed 
        ? NeoComicTheme.elevationPressed 
        : (widget.shadows ?? NeoComicTheme.elevation2);
    
    Widget button = AnimatedBuilder(
      animation: _pressController,
      builder: (context, child) {
        return Transform.translate(
          offset: _isPressed ? _pressOffset.value * 60 : Offset.zero,
          child: child,
        );
      },
      child: Container(
        width: widget.width,
        height: widget.height ?? 48,
        padding: widget.padding ?? const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: radius,
          border: Border.all(color: bColor, width: 2.5),
          boxShadow: boxShadows,
        ),
        child: Center(
          child: widget.isLoading
              ? SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    valueColor: AlwaysStoppedAnimation<Color>(txtColor),
                  ),
                )
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (widget.leadingIcon != null) ...[
                      widget.leadingIcon!,
                      SizedBox(width: NeoComicTheme.spaceSm),
                    ],
                    Text(
                      widget.label,
                      style: theme.labelLg.copyWith(
                        color: txtColor,
                        letterSpacing: 0.02,
                      ),
                    ),
                    if (widget.trailingIcon != null) ...[
                      SizedBox(width: NeoComicTheme.spaceSm),
                      widget.trailingIcon!,
                    ],
                  ],
                ),
        ),
      ),
    );
    
    if (widget.onPressed != null && !widget.isLoading) {
      return GestureDetector(
        onTapDown: _handleTapDown,
        onTapUp: _handleTapUp,
        onTapCancel: _handleTapCancel,
        child: button,
      );
    }
    
    return Opacity(
      opacity: widget.onPressed != null ? 1.0 : 0.5,
      child: button,
    );
  }
}

/// Radial capture dock button (circular FAB-style)
class NeoCaptureDockButton extends StatefulWidget {
  final VoidCallback? onPressed;
  final Widget? icon;
  final Color? backgroundColor;
  final double size;
  final bool isExpanded;
  
  const NeoCaptureDockButton({
    super.key,
    this.onPressed,
    this.icon,
    this.backgroundColor,
    this.size = 56,
    this.isExpanded = false,
  });
  
  @override
  State<NeoCaptureDockButton> createState() => _NeoCaptureDockButtonState();
}

class _NeoCaptureDockButtonState extends State<NeoCaptureDockButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _scaleController;
  bool _isPressed = false;
  
  @override
  void initState() {
    super.initState();
    _scaleController = AnimationController(
      duration: const Duration(milliseconds: 100),
      vsync: this,
    );
  }
  
  @override
  void dispose() {
    _scaleController.dispose();
    super.dispose();
  }
  
  void _handleTapDown(TapDownDetails details) {
    if (widget.onPressed != null) {
      setState(() => _isPressed = true);
      _scaleController.forward();
    }
  }
  
  void _handleTapUp(TapUpDetails details) {
    if (widget.onPressed != null) {
      setState(() => _isPressed = false);
      _scaleController.reverse();
      widget.onPressed!();
    }
  }
  
  void _handleTapCancel() {
    setState(() => _isPressed = false);
    _scaleController.reverse();
  }
  
  @override
  Widget build(BuildContext context) {
    final theme = context.neoComic;
    final bgColor = widget.backgroundColor ?? theme.electricLime;
    
    return GestureDetector(
      onTapDown: _handleTapDown,
      onTapUp: _handleTapUp,
      onTapCancel: _handleTapCancel,
      child: AnimatedScale(
        scale: _isPressed ? 0.95 : 1.0,
        duration: const Duration(milliseconds: 100),
        curve: Curves.easeOut,
        child: AnimatedRotation(
          turns: widget.isExpanded ? 0.125 : 0, // 45 degrees when expanded
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutBack,
          child: Container(
            width: widget.size,
            height: widget.size,
            decoration: BoxDecoration(
              color: bgColor,
              shape: BoxShape.circle,
              border: Border.all(color: theme.inkBlack, width: 3),
              boxShadow: [
                BoxShadow(
                  color: theme.inkBlack,
                  offset: Offset(widget.isExpanded ? 6 : 4, widget.isExpanded ? 6 : 4),
                  blurRadius: 0,
                ),
              ],
            ),
            child: Center(
              child: widget.icon ??
                  Icon(
                    widget.isExpanded ? Icons.close : Icons.add_rounded,
                    size: widget.size * 0.5,
                    color: Colors.white,
                  ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Satellite button for capture dock expansion
class NeoSatelliteButton extends StatefulWidget {
  final String label;
  final String category; // ideas, tasks, people, things
  final VoidCallback? onPressed;
  final Widget? icon;
  final double size;
  
  const NeoSatelliteButton({
    super.key,
    required this.label,
    required this.category,
    this.onPressed,
    this.icon,
    this.size = 48,
  });
  
  @override
  State<NeoSatelliteButton> createState() => _NeoSatelliteButtonState();
}

class _NeoSatelliteButtonState extends State<NeoSatelliteButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _scaleController;
  bool _isPressed = false;
  
  @override
  void initState() {
    super.initState();
    _scaleController = AnimationController(
      duration: const Duration(milliseconds: 100),
      vsync: this,
    );
  }
  
  @override
  void dispose() {
    _scaleController.dispose();
    super.dispose();
  }
  
  void _handleTapDown(TapDownDetails details) {
    if (widget.onPressed != null) {
      setState(() => _isPressed = true);
      _scaleController.forward();
    }
  }
  
  void _handleTapUp(TapUpDetails details) {
    if (widget.onPressed != null) {
      setState(() => _isPressed = false);
      _scaleController.reverse();
      widget.onPressed!();
    }
  }
  
  void _handleTapCancel() {
    setState(() => _isPressed = false);
    _scaleController.reverse();
  }
  
  @override
  Widget build(BuildContext context) {
    final theme = context.neoComic;
    final catColor = theme.categoryColor(widget.category);
    
    return GestureDetector(
      onTapDown: _handleTapDown,
      onTapUp: _handleTapUp,
      onTapCancel: _handleTapCancel,
      child: AnimatedScale(
        scale: _isPressed ? 0.95 : 1.0,
        duration: const Duration(milliseconds: 100),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: widget.size,
              height: widget.size,
              decoration: BoxDecoration(
                color: catColor,
                shape: BoxShape.circle,
                border: Border.all(color: theme.inkBlack, width: 3),
                boxShadow: [
                  BoxShadow(
                    color: theme.inkBlack,
                    offset: const Offset(3, 3),
                    blurRadius: 0,
                  ),
                ],
              ),
              child: Center(
                child: widget.icon ??
                    Text(
                      widget.label[0].toUpperCase(),
                      style: theme.headlineMd.copyWith(color: Colors.white),
                    ),
              ),
            ),
            SizedBox(height: NeoComicTheme.spaceXs),
            Text(
              widget.label,
              style: theme.labelSm.copyWith(
                color: theme.inkBlack,
                shadows: [
                  Shadow(
                    color: Colors.white.withOpacity(0.8),
                    offset: const Offset(1, 1),
                    blurRadius: 0,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}