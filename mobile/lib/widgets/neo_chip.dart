import 'package:flutter/material.dart';
import '../theme/neo_comic_theme.dart';

/// Neo-Comic style chip/badge with hard shadows and ink borders
class NeoChip extends StatelessWidget {
  final String label;
  final Color? backgroundColor;
  final Color? textColor;
  final Color? borderColor;
  final VoidCallback? onTap;
  final bool isSelected;
  final bool isDeletable;
  final VoidCallback? onDelete;
  final double? rotation;
  final EdgeInsetsGeometry? padding;
  
  const NeoChip({
    super.key,
    required this.label,
    this.backgroundColor,
    this.textColor,
    this.borderColor,
    this.onTap,
    this.isSelected = false,
    this.isDeletable = false,
    this.onDelete,
    this.rotation,
    this.padding,
  });
  
  @override
  Widget build(BuildContext context) {
    final theme = context.neoComic;
    final bgColor = backgroundColor ?? (isSelected ? theme.electricLime : Colors.white);
    final txtColor = textColor ?? (isSelected ? Colors.white : theme.inkBlack);
    final bColor = borderColor ?? theme.inkBlack;
    final rotate = rotation ?? (isSelected ? -0.03 : 0); // slight tilt for selected
    
    Widget chip = Container(
      padding: padding ?? const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: theme.borderRadiusFull,
        border: Border.all(color: bColor, width: 2),
        boxShadow: NeoComicTheme.elevation1,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: theme.labelMd.copyWith(color: txtColor),
          ),
          if (isDeletable) ...[
            SizedBox(width: NeoComicTheme.spaceXs),
            GestureDetector(
              onTap: onDelete,
              child: Icon(
                Icons.close,
                size: 14,
                color: txtColor,
              ),
            ),
          ],
        ],
      ),
    );
    
    if (rotate != 0) {
      chip = Transform.rotate(
        angle: rotate,
        child: chip,
      );
    }
    
    if (onTap != null) {
      return GestureDetector(
        onTap: onTap,
        child: chip,
      );
    }
    
    return chip;
  }
}

/// Filter chip that can be selected/deselected
class NeoFilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final ValueChanged<bool>? onSelected;
  final Color? selectedColor;
  final String? category; // for category-based color
  
  const NeoFilterChip({
    super.key,
    required this.label,
    required this.isSelected,
    this.onSelected,
    this.selectedColor,
    this.category,
  });
  
  @override
  Widget build(BuildContext context) {
    final theme = context.neoComic;
    final catColor = category != null ? theme.categoryColor(category!) : theme.electricLime;
    final bgColor = isSelected ? (selectedColor ?? catColor) : Colors.white;
    final txtColor = isSelected ? Colors.white : theme.inkBlack;
    
    return GestureDetector(
      onTap: () => onSelected?.call(!isSelected),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: theme.borderRadiusFull,
          border: Border.all(
            color: theme.inkBlack,
            width: 2,
          ),
          boxShadow: NeoComicTheme.elevation1,
        ),
        child: Text(
          label,
          style: theme.labelMd.copyWith(color: txtColor),
        ),
      ),
    );
  }
}

/// Sticker badge for category labels
class NeoStickerBadge extends StatelessWidget {
  final String label;
  final String category; // ideas, tasks, people, things, system
  final double rotation;
  final EdgeInsetsGeometry? padding;
  
  const NeoStickerBadge({
    super.key,
    required this.label,
    required this.category,
    this.rotation = -0.035, // ~2 degrees
    this.padding,
  });
  
  @override
  Widget build(BuildContext context) {
    final theme = context.neoComic;
    final color = theme.categoryColor(category);
    
    return Transform.rotate(
      angle: rotation,
      child: Container(
        padding: padding ?? const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: color,
          borderRadius: theme.borderRadiusFull,
          border: Border.all(color: theme.inkBlack, width: 2),
          boxShadow: [
            BoxShadow(
              color: theme.inkBlack,
              offset: const Offset(2, 2),
              blurRadius: 0,
            ),
          ],
        ),
        child: Text(
          label,
          style: theme.labelSm.copyWith(color: Colors.white),
        ),
      ),
    );
  }
}