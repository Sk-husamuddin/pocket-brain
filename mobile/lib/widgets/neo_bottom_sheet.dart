import 'package:flutter/material.dart';
import '../theme/neo_comic_theme.dart';
import 'neo_button.dart';
import 'neo_card.dart';

/// Neo-Comic style bottom sheet with hard shadows
class NeoBottomSheet extends StatelessWidget {
  final Widget child;
  final String? title;
  final List<Widget>? actions;
  final double? initialHeight;
  final double? maxHeight;
  final bool isDismissible;
  final bool enableDrag;
  
  const NeoBottomSheet({
    super.key,
    required this.child,
    this.title,
    this.actions,
    this.initialHeight,
    this.maxHeight,
    this.isDismissible = true,
    this.enableDrag = true,
  });
  
  static Future<T?> show<T>({
    required BuildContext context,
    required Widget child,
    String? title,
    List<Widget>? actions,
    double? initialHeight,
    double? maxHeight,
    bool isDismissible = true,
    bool enableDrag = true,
  }) {
    return showModalBottomSheet<T>(
      context: context,
      isDismissible: isDismissible,
      enableDrag: enableDrag,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => NeoBottomSheet(
        child: child,
        title: title,
        actions: actions,
        initialHeight: initialHeight,
        maxHeight: maxHeight,
      ),
    );
  }
  
  @override
  Widget build(BuildContext context) {
    final theme = context.neoComic;
    final maxH = maxHeight ?? MediaQuery.of(context).size.height * 0.85;
    final initialH = initialHeight ?? MediaQuery.of(context).size.height * 0.5;
    
    return DraggableScrollableSheet(
      initialChildSize: initialH / MediaQuery.of(context).size.height,
      maxChildSize: maxH / MediaQuery.of(context).size.height,
      minChildSize: 0.25,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: theme.borderRadiusXl.copyWith(
              topLeft: const Radius.circular(24),
              topRight: const Radius.circular(24),
            ),
            border: Border.all(color: theme.inkBlack, width: 2.5),
            boxShadow: NeoComicTheme.elevation3,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Drag handle
              Container(
                margin: EdgeInsets.only(top: NeoComicTheme.spaceSm),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: theme.outlineVariant,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              
              // Title and actions
              if (title != null || (actions != null && actions!.isNotEmpty))
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: NeoComicTheme.spaceMd,
                    vertical: NeoComicTheme.spaceSm,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      if (title != null)
                        Text(
                          title!,
                          style: theme.headlineMd.copyWith(color: theme.inkBlack),
                        ),
                      if (actions != null && actions!.isNotEmpty)
                        Row(
                          children: actions!,
                        ),
                    ],
                  ),
                ),
              
              // Divider
              if (title != null || (actions != null && actions!.isNotEmpty))
                Container(
                  height: 2.5,
                  color: theme.inkBlack,
                  margin: EdgeInsets.symmetric(horizontal: NeoComicTheme.spaceMd),
                ),
              
              // Content
              Expanded(
                child: SingleChildScrollView(
                  controller: scrollController,
                  padding: EdgeInsets.all(NeoComicTheme.spaceMd),
                  child: child,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Confirmation bottom sheet for high-risk entries
class NeoConfirmSheet extends StatelessWidget {
  final String title;
  final String message;
  final String confirmLabel;
  final String cancelLabel;
  final Color? confirmColor;
  final VoidCallback? onConfirm;
  final VoidCallback? onCancel;
  final Widget? extraContent;
  
  const NeoConfirmSheet({
    super.key,
    required this.title,
    required this.message,
    this.confirmLabel = 'Confirm',
    this.cancelLabel = 'Cancel',
    this.confirmColor,
    this.onConfirm,
    this.onCancel,
    this.extraContent,
  });
  
  static Future<bool?> show({
    required BuildContext context,
    required String title,
    required String message,
    String confirmLabel = 'Confirm',
    String cancelLabel = 'Cancel',
    Color? confirmColor,
    Widget? extraContent,
  }) {
    return NeoBottomSheet.show<bool>(
      context: context,
      title: title,
      child: NeoConfirmSheet(
        title: title,
        message: message,
        confirmLabel: confirmLabel,
        cancelLabel: cancelLabel,
        confirmColor: confirmColor,
        extraContent: extraContent,
      ),
    );
  }
  
  @override
  Widget build(BuildContext context) {
    final theme = context.neoComic;
    final confirmBg = confirmColor ?? theme.electricLime;
    
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          message,
          style: theme.bodyLg.copyWith(color: theme.onSurface),
        ),
        if (extraContent != null) ...[
          SizedBox(height: NeoComicTheme.spaceMd),
          extraContent!,
        ],
        SizedBox(height: NeoComicTheme.spaceXl),
        Row(
          children: [
            Expanded(
              child: NeoButton.ghost(
                label: cancelLabel,
                onPressed: () {
                  Navigator.pop(context, false);
                  onCancel?.call();
                },
              ),
            ),
            SizedBox(width: NeoComicTheme.spaceMd),
            Expanded(
              child: NeoButton(
                label: confirmLabel,
                onPressed: () {
                  Navigator.pop(context, true);
                  onConfirm?.call();
                },
                backgroundColor: confirmBg,
                textColor: Colors.white,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Sum mismatch choice bottom sheet
class NeoSumMismatchSheet extends StatelessWidget {
  final int writtenTotal;
  final int computedTotal;
  final ValueChanged<String>? onChoose; // 'written' or 'computed'
  final VoidCallback? onCancel;
  
  const NeoSumMismatchSheet({
    super.key,
    required this.writtenTotal,
    required this.computedTotal,
    this.onChoose,
    this.onCancel,
  });
  
  static Future<String?> show({
    required BuildContext context,
    required int writtenTotal,
    required int computedTotal,
  }) {
    return NeoBottomSheet.show<String>(
      context: context,
      title: 'Sum Mismatch',
      child: NeoSumMismatchSheet(
        writtenTotal: writtenTotal,
        computedTotal: computedTotal,
      ),
    );
  }
  
  @override
  Widget build(BuildContext context) {
    final theme = context.neoComic;
    
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'The written total ($writtenTotal) differs from the computed total ($computedTotal). Which one should we use?',
          style: theme.bodyLg.copyWith(color: theme.onSurface),
        ),
        SizedBox(height: NeoComicTheme.spaceXl),
        
        // Written option
        NeoCard(
          backgroundColor: theme.canvasCream,
          borderColor: theme.electricLime,
          padding: EdgeInsets.all(NeoComicTheme.spaceMd),
          onTap: () {
            Navigator.pop(context, 'written');
            onChoose?.call('written');
          },
          child: Row(
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: theme.electricLime,
                  shape: BoxShape.circle,
                  border: Border.all(color: theme.inkBlack, width: 2),
                ),
                child: const Icon(Icons.check, size: 16, color: Colors.white),
              ),
              SizedBox(width: NeoComicTheme.spaceMd),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Written Total',
                      style: theme.labelMd.copyWith(color: theme.inkBlack),
                    ),
                    Text(
                      '$writtenTotal',
                      style: theme.headlineLg.copyWith(color: theme.electricLime),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        
        SizedBox(height: NeoComicTheme.spaceMd),
        
        // Computed option
        NeoCard(
          backgroundColor: theme.canvasCream,
          borderColor: theme.electricViolet,
          padding: EdgeInsets.all(NeoComicTheme.spaceMd),
          onTap: () {
            Navigator.pop(context, 'computed');
            onChoose?.call('computed');
          },
          child: Row(
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: theme.electricViolet,
                  shape: BoxShape.circle,
                  border: Border.all(color: theme.inkBlack, width: 2),
                ),
                child: const Icon(Icons.check, size: 16, color: Colors.white),
              ),
              SizedBox(width: NeoComicTheme.spaceMd),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Computed Total',
                      style: theme.labelMd.copyWith(color: theme.inkBlack),
                    ),
                    Text(
                      '$computedTotal',
                      style: theme.headlineLg.copyWith(color: theme.electricViolet),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        
        SizedBox(height: NeoComicTheme.spaceXl),
        
        // Cancel
        NeoButton.ghost(
          label: 'Cancel',
          onPressed: () {
            Navigator.pop(context);
            onCancel?.call();
          },
        ),
      ],
    );
  }
}