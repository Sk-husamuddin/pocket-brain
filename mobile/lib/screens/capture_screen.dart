import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../theme/neo_comic_theme.dart';
import '../widgets/neo_card.dart';
import '../widgets/neo_chip.dart';
import '../widgets/neo_button.dart';
import '../providers/engine_provider.dart';
import '../models/entry.dart';

/// Capture screen with radial capture dock
class CaptureScreen extends ConsumerStatefulWidget {
  const CaptureScreen({super.key});
  
  @override
  ConsumerState<CaptureScreen> createState() => _CaptureScreenState();
}

class _CaptureScreenState extends ConsumerState<CaptureScreen>
    with TickerProviderStateMixin {
  late AnimationController _expandController;
  late Animation<double> _expandAnimation;
  bool _isExpanded = false;
  
  @override
  void initState() {
    super.initState();
    _expandController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _expandAnimation = CurvedAnimation(
      parent: _expandController,
      curve: Curves.easeOutBack,
    );
  }
  
  @override
  void dispose() {
    _expandController.dispose();
    super.dispose();
  }
  
  void _toggleExpanded() {
    setState(() {
      _isExpanded = !_isExpanded;
      if (_isExpanded) {
        _expandController.forward();
      } else {
        _expandController.reverse();
      }
    });
  }
  
  @override
  Widget build(BuildContext context) {
    final theme = context.neoComic;
    
    return Scaffold(
      backgroundColor: theme.canvasCream,
      body: SafeArea(
        child: Stack(
          children: [
            // Main content
            SingleChildScrollView(
              padding: EdgeInsets.only(
                left: NeoComicTheme.margin,
                right: NeoComicTheme.margin,
                top: NeoComicTheme.margin,
                bottom: NeoComicTheme.captureDockOffset + NeoComicTheme.spaceXl,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Row(
                    children: [
                      Text(
                        'Capture',
                        style: theme.headlineLg.copyWith(color: theme.inkBlack),
                      ),
                      const Spacer(),
                      NeoChip(
                        label: 'Ready',
                        backgroundColor: theme.electricLime.withOpacity(0.15),
                        textColor: theme.electricLime,
                      ),
                    ],
                  ),
                  
                  SizedBox(height: NeoComicTheme.spaceXl),
                  
                  // Quick capture options
                  Text(
                    'Quick capture',
                    style: theme.headlineMd.copyWith(color: theme.inkBlack),
                  ),
                  SizedBox(height: NeoComicTheme.spaceMd),
                  
                  _CaptureOptionCard(
                    theme: theme,
                    icon: Icons.camera_alt_rounded,
                    label: 'Photo',
                    subtitle: 'Scan document, receipt, or handwritten note',
                    category: 'ideas',
                    onTap: () => _capturePhoto(context),
                  ),
                  
                  SizedBox(height: NeoComicTheme.spaceMd),
                  
                  _CaptureOptionCard(
                    theme: theme,
                    icon: Icons.mic_rounded,
                    label: 'Voice',
                    subtitle: 'Record a voice memo or dictation',
                    category: 'tasks',
                    onTap: () => _captureVoice(context),
                  ),
                  
                  SizedBox(height: NeoComicTheme.spaceMd),
                  
                  _CaptureOptionCard(
                    theme: theme,
                    icon: Icons.edit_rounded,
                    label: 'Text',
                    subtitle: 'Type a quick note, todo, or idea',
                    category: 'things',
                    onTap: () => _captureText(context),
                  ),
                  
                  SizedBox(height: NeoComicTheme.spaceXl),
                  
                  // Recent entries preview
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Recent',
                        style: theme.headlineMd.copyWith(color: theme.inkBlack),
                      ),
                      TextButton(
                        onPressed: () => GoRouter.of(context).go('/home'),
                        child: Text(
                          'View all',
                          style: theme.labelMd.copyWith(color: theme.electricLime),
                        ),
                      ),
                    ],
                  ),
                  
                  SizedBox(height: NeoComicTheme.spaceMd),
                  
                  _RecentEntriesPreview(theme: theme),
                ],
              ),
            ),
            
            // Radial capture dock (fixed at bottom)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: _RadialCaptureDock(
                isExpanded: _isExpanded,
                onToggle: _toggleExpanded,
                theme: theme,
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  void _capturePhoto(BuildContext context) {
    final theme = context.neoComic;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Photo capture - not implemented yet'),
        backgroundColor: theme.electricLime,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: theme.borderRadiusMd,
          side: BorderSide(color: theme.inkBlack, width: 2.5),
        ),
      ),
    );
  }
  
  void _captureVoice(BuildContext context) {
    final theme = context.neoComic;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Voice capture - not implemented yet'),
        backgroundColor: theme.electricViolet,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: theme.borderRadiusMd,
          side: BorderSide(color: theme.inkBlack, width: 2.5),
        ),
      ),
    );
  }
  
  void _captureText(BuildContext context) {
    _showTextInputDialog(context);
  }
  
  void _showTextInputDialog(BuildContext context) {
    final controller = TextEditingController();
    final theme = context.neoComic;
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: theme.borderRadiusXl,
          side: BorderSide(color: theme.inkBlack, width: 2.5),
        ),
        title: Text('Quick Note', style: theme.headlineMd),
        content: TextField(
          controller: controller,
          maxLines: 4,
          decoration: InputDecoration(
            hintText: 'Type your note...',
            hintStyle: theme.bodyMd.copyWith(color: theme.outlineVariant),
            border: OutlineInputBorder(
              borderRadius: theme.borderRadiusMd,
              borderSide: BorderSide(color: theme.inkBlack, width: 2.5),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: theme.borderRadiusMd,
              borderSide: BorderSide(color: theme.electricLime, width: 3),
            ),
          ),
          style: theme.bodyMd,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: theme.labelMd.copyWith(color: theme.onSurfaceVariant)),
          ),
          NeoButton.primary(
            label: 'Save',
            onPressed: () async {
              final text = controller.text.trim();
              if (text.isNotEmpty) {
                Navigator.pop(context);
                await ref.read(initializedEngineProvider.future).then((e) => e.captureText(text));
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Saved!'),
                      backgroundColor: theme.electricLime,
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                }
              }
            },
          ),
        ],
      ),
    );
  }
}

class _CaptureOptionCard extends StatelessWidget {
  final NeoComicTheme theme;
  final IconData icon;
  final String label;
  final String subtitle;
  final String category;
  final VoidCallback onTap;
  
  const _CaptureOptionCard({
    super.key,
    required this.theme,
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.category,
    required this.onTap,
  });
  
  @override
  Widget build(BuildContext context) {
    final catColor = theme.categoryColor(category);
    
    return CategorizedNeoCard(
      category: category,
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: catColor.withOpacity(0.15),
              borderRadius: theme.borderRadiusLg,
              border: Border.all(color: catColor, width: 2),
            ),
            child: Icon(icon, color: catColor, size: 28),
          ),
          SizedBox(width: NeoComicTheme.spaceMd),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: theme.headlineMd.copyWith(color: theme.inkBlack)),
                Text(subtitle, style: theme.bodyMd.copyWith(color: theme.onSurfaceVariant)),
              ],
            ),
          ),
          Icon(
            Icons.chevron_right_rounded,
            color: theme.outline,
            size: 24,
          ),
        ],
      ),
    );
  }
}

class _RecentEntriesPreview extends ConsumerWidget {
  final NeoComicTheme theme;
  
  const _RecentEntriesPreview({required this.theme});
  
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entriesAsync = ref.watch(watchEntriesProvider(const WatchEntriesParams(limit: 3)));
    
    return entriesAsync.when(
      data: (entries) {
        if (entries.isEmpty) {
          return NeoCard(
            margin: EdgeInsets.only(bottom: NeoComicTheme.spaceMd),
            padding: EdgeInsets.all(NeoComicTheme.spaceLg),
            child: Center(
              child: Text(
                'No recent entries',
                style: theme.bodyMd.copyWith(color: theme.onSurfaceVariant),
              ),
            ),
          );
        }
        
        return Column(
          children: entries.map((entry) => _RecentEntryItem(entry: entry, theme: theme)).toList(),
        );
      },
      loading: () => NeoCard(
        margin: EdgeInsets.only(bottom: NeoComicTheme.spaceMd),
        padding: EdgeInsets.all(NeoComicTheme.spaceLg),
        child: Center(
          child: CircularProgressIndicator(color: theme.electricLime, strokeWidth: 3),
        ),
      ),
      error: (e, _) => NeoCard(
        margin: EdgeInsets.only(bottom: NeoComicTheme.spaceMd),
        padding: EdgeInsets.all(NeoComicTheme.spaceLg),
        borderColor: theme.error,
        backgroundColor: theme.error.withOpacity(0.05),
        child: Center(
          child: Text('Error loading entries', style: theme.bodyMd.copyWith(color: theme.error)),
        ),
      ),
    );
  }
}

class _RecentEntryItem extends StatelessWidget {
  final Entry entry;
  final NeoComicTheme theme;
  
  const _RecentEntryItem({required this.entry, required this.theme});
  
  @override
  Widget build(BuildContext context) {
    final category = Entry.categoryForType(entry.type);
    
    return CategorizedNeoCard(
      category: category,
      margin: EdgeInsets.only(bottom: NeoComicTheme.spaceSm),
      padding: EdgeInsets.all(NeoComicTheme.spaceMd),
      child: Row(
        children: [
          NeoStickerBadge(
            label: entry.type.name.toUpperCase(),
            category: category,
          ),
          SizedBox(width: NeoComicTheme.spaceMd),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.title,
                  style: theme.bodyLg.copyWith(color: theme.inkBlack),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (entry.body.isNotEmpty)
                  Text(
                    entry.body,
                    style: theme.bodySm.copyWith(color: theme.onSurfaceVariant),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
          ),
          NeoChip(
            label: entry.status.name.toUpperCase(),
            backgroundColor: _getStatusColor(entry.status).withOpacity(0.15),
            textColor: _getStatusColor(entry.status),
          ),
        ],
      ),
    );
  }
  
  Color _getStatusColor(EntryStatus status) {
    switch (status) {
      case EntryStatus.saved:
        return theme.electricLime;
      case EntryStatus.needsConfirm:
        return theme.sunnyMarigold;
      case EntryStatus.discarded:
        return theme.bubblegumPink;
    }
  }
}

/// Radial capture dock with expanding satellite buttons
class _RadialCaptureDock extends StatelessWidget {
  final bool isExpanded;
  final VoidCallback onToggle;
  final NeoComicTheme theme;
  
  const _RadialCaptureDock({
    super.key,
    required this.isExpanded,
    required this.onToggle,
    required this.theme,
  });
  
  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Satellite buttons (appear when expanded)
        AnimatedOpacity(
          opacity: isExpanded ? 1.0 : 0.0,
          duration: const Duration(milliseconds: 200),
          child: AnimatedScale(
            scale: isExpanded ? 1.0 : 0.8,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOutBack,
            child: Visibility(
              visible: isExpanded,
              maintainSize: true,
              maintainAnimation: true,
              maintainState: true,
              child: Padding(
                padding: EdgeInsets.only(bottom: NeoComicTheme.spaceLg),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _SatelliteButton(
                      label: 'Idea',
                      category: 'ideas',
                      theme: theme,
                      angle: -135,
                      onTap: () {
                        onToggle();
                        _handleCapture(context, EntryType.idea);
                      },
                    ),
                    SizedBox(width: NeoComicTheme.spaceLg),
                    _SatelliteButton(
                      label: 'Task',
                      category: 'tasks',
                      theme: theme,
                      angle: -90,
                      onTap: () {
                        onToggle();
                        _handleCapture(context, EntryType.todo);
                      },
                    ),
                    SizedBox(width: NeoComicTheme.spaceLg),
                    _SatelliteButton(
                      label: 'Person',
                      category: 'people',
                      theme: theme,
                      angle: -45,
                      onTap: () {
                        onToggle();
                        _handleCapture(context, EntryType.khata);
                      },
                    ),
                    SizedBox(width: NeoComicTheme.spaceLg),
                    _SatelliteButton(
                      label: 'Thing',
                      category: 'things',
                      theme: theme,
                      angle: 0,
                      onTap: () {
                        onToggle();
                        _handleCapture(context, EntryType.thing);
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        
        // Main capture button
        Padding(
          padding: EdgeInsets.only(
            bottom: NeoComicTheme.spaceLg,
            left: NeoComicTheme.margin,
            right: NeoComicTheme.margin,
          ),
          child: Center(
            child: NeoCaptureDockButton(
              onPressed: onToggle,
              isExpanded: isExpanded,
              size: 64,
            ),
          ),
        ),
      ],
    );
  }
  
  void _handleCapture(BuildContext context, EntryType type) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Capture $type - not implemented yet'),
        backgroundColor: theme.categoryColor(Entry.categoryForType(type)),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: theme.borderRadiusMd,
          side: BorderSide(color: theme.inkBlack, width: 2.5),
        ),
      ),
    );
  }
}

class _SatelliteButton extends StatelessWidget {
  final String label;
  final String category;
  final NeoComicTheme theme;
  final double angle;
  final VoidCallback onTap;
  
  const _SatelliteButton({
    super.key,
    required this.label,
    required this.category,
    required this.theme,
    required this.angle,
    required this.onTap,
  });
  
  @override
  Widget build(BuildContext context) {
    final catColor = theme.categoryColor(category);
    
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: catColor,
              shape: BoxShape.circle,
              border: Border.all(color: theme.inkBlack, width: 3),
              boxShadow: [
                BoxShadow(
                  color: theme.inkBlack,
                  offset: const Offset(4, 4),
                  blurRadius: 0,
                ),
              ],
            ),
            child: Center(
              child: Text(
                label[0].toUpperCase(),
                style: theme.headlineMd.copyWith(color: Colors.white),
              ),
            ),
          ),
          SizedBox(height: NeoComicTheme.spaceXs),
          Text(
            label,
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
    );
  }
}