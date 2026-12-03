import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'theme/neo_comic_theme.dart';
import 'screens/home_screen.dart';
import 'screens/map_screen.dart';
import 'screens/capture_screen.dart';
import 'screens/reminders_screen.dart';
import 'screens/lab_screen.dart';
import 'widgets/neo_card.dart';
import 'widgets/neo_chip.dart';
import 'widgets/neo_button.dart';
import 'widgets/neo_bottom_sheet.dart';
import 'engine/mock_brain_engine.dart';
import 'providers/engine_provider.dart';
import 'models/entry.dart';
import 'models/trace.dart';
import 'models/graph.dart';
import 'models/responses.dart';

/// Main app entry point
void main() {
  runApp(
    const ProviderScope(
      child: PocketBrainApp(),
    ),
  );
}

/// Pocket Brain App with Neo-Comic theme
class PocketBrainApp extends ConsumerWidget {
  const PocketBrainApp({super.key});
  
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Initialize mock engine
    ref.watch(initializedEngineProvider);
    
    return MaterialApp.router(
      title: 'Pocket Brain',
      debugShowCheckedModeBanner: false,
      theme: createNeoComicTheme(brightness: Brightness.light),
      darkTheme: createNeoComicTheme(brightness: Brightness.dark),
      themeMode: ThemeMode.light, // Force light mode for Neo-Comic design
      routerConfig: _router,
    );
  }
}

/// Navigation shell with bottom tabs
class _NavShell extends ConsumerStatefulWidget {
  final Widget child;
  
  const _NavShell({required this.child});
  
  @override
  ConsumerState<_NavShell> createState() => _NavShellState();
}

class _NavShellState extends ConsumerState<_NavShell> {
  int _currentIndex = 0;
  
  static const List<_NavItem> _navItems = [
    _NavItem(icon: Icons.home_rounded, label: 'Home', route: '/home'),
    _NavItem(icon: Icons.map_rounded, label: 'Map', route: '/map'),
    _NavItem(icon: Icons.add_rounded, label: 'Capture', route: '/capture', isCenter: true),
    _NavItem(icon: Icons.alarm_rounded, label: 'Reminders', route: '/reminders'),
    _NavItem(icon: Icons.science_rounded, label: 'Lab', route: '/lab'),
  ];
  
  @override
  Widget build(BuildContext context) {
    final theme = context.neoComic;
    final location = GoRouterState.of(context).uri.toString();
    
    // Update current index based on route
    for (int i = 0; i < _navItems.length; i++) {
      if (location.startsWith(_navItems[i].route)) {
        _currentIndex = i;
        break;
      }
    }
    
    return Scaffold(
      body: widget.child,
      bottomNavigationBar: _NeoBottomNavBar(
        currentIndex: _currentIndex,
        items: _navItems,
        onTap: (index) {
          context.go(_navItems[index].route);
        },
        theme: theme,
      ),
    );
  }
}

/// Neo-Comic bottom navigation bar
class _NeoBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final List<_NavItem> items;
  final ValueChanged<int> onTap;
  final NeoComicTheme theme;
  
  const _NeoBottomNavBar({
    required this.currentIndex,
    required this.items,
    required this.onTap,
    required this.theme,
  });
  
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: theme.canvasCream,
        border: Border(
          top: BorderSide(color: theme.inkBlack, width: 2.5),
        ),
        boxShadow: [
          BoxShadow(
            color: theme.inkBlack,
            offset: const Offset(0, -4),
            blurRadius: 0,
            spreadRadius: 4,
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: NeoComicTheme.spaceMd,
            vertical: NeoComicTheme.spaceSm,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(items.length, (index) {
              final item = items[index];
              final isSelected = index == currentIndex;
              final isCenter = item.isCenter;
              
              if (isCenter) {
                // Center capture button - larger
                return Expanded(
                  child: Center(
                    child: NeoCaptureDockButton(
                      onPressed: () => onTap(index),
                      isExpanded: false,
                      size: 64,
                    ),
                  ),
                );
              }
              
              return Expanded(
                child: GestureDetector(
                  onTap: () => onTap(index),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeOut,
                    padding: EdgeInsets.symmetric(vertical: NeoComicTheme.spaceSm),
                    decoration: BoxDecoration(
                      color: isSelected 
                          ? theme.electricLime.withOpacity(0.15)
                          : Colors.transparent,
                      borderRadius: theme.borderRadiusMd,
                      border: isSelected
                          ? Border.all(color: theme.electricLime, width: 2)
                          : null,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          item.icon,
                          color: isSelected ? theme.electricLime : theme.onSurfaceVariant,
                          size: 24,
                        ),
                        SizedBox(height: 2),
                        Text(
                          item.label,
                          style: theme.labelSm.copyWith(
                            color: isSelected ? theme.electricLime : theme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

class _NavItem {
  final IconData icon;
  final String label;
  final String route;
  final bool isCenter;
  
  const _NavItem({
    required this.icon,
    required this.label,
    required this.route,
    this.isCenter = false,
  });
}

/// Router configuration
final _router = GoRouter(
  initialLocation: '/home',
  routes: [
    ShellRoute(
      builder: (context, state, child) => _NavShell(child: child),
      routes: [
        GoRoute(
          path: '/home',
          builder: (context, state) => const HomeScreen(),
        ),
        GoRoute(
          path: '/map',
          builder: (context, state) => const MapScreen(),
        ),
        GoRoute(
          path: '/capture',
          builder: (context, state) => const CaptureScreen(),
        ),
        GoRoute(
          path: '/reminders',
          builder: (context, state) => const RemindersScreen(),
        ),
        GoRoute(
          path: '/lab',
          builder: (context, state) => const LabScreen(),
        ),
        GoRoute(
          path: '/entry/:id',
          builder: (context, state) => _EntryDetailScreen(entryId: state.pathParameters['id']!),
        ),
      ],
    ),
  ],
);

/// Entry detail screen
class _EntryDetailScreen extends ConsumerWidget {
  final String entryId;
  
  const _EntryDetailScreen({required this.entryId});
  
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.neoComic;
    final entryFuture = ref.watch(initializedEngineProvider.future).then((e) => e.getEntry(entryId));
    
    return Scaffold(
      backgroundColor: theme.canvasCream,
      body: SafeArea(
        child: FutureBuilder<Entry?>(
          future: entryFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Center(
                child: CircularProgressIndicator(color: theme.electricLime, strokeWidth: 3),
              );
            }
            
            final entry = snapshot.data;
            if (entry == null) {
              return Center(
                child: Text('Entry not found', style: theme.headlineMd),
              );
            }
            
            return _EntryDetailContent(entry: entry, theme: theme);
          },
        ),
      ),
    );
  }
}

class _EntryDetailContent extends StatelessWidget {
  final Entry entry;
  final NeoComicTheme theme;
  
  const _EntryDetailContent({required this.entry, required this.theme});
  
  @override
  Widget build(BuildContext context) {
    final category = Entry.categoryForType(entry.type);
    
    return SingleChildScrollView(
      padding: EdgeInsets.all(NeoComicTheme.margin),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Back button
          NeoButton.ghost(
            label: 'Back',
            leadingIcon: const Icon(Icons.arrow_back_rounded, size: 18),
            onPressed: () => Navigator.pop(context),
          ),
          
          SizedBox(height: NeoComicTheme.spaceLg),
          
          // Entry header
          Row(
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
                      style: theme.headlineLg.copyWith(color: theme.inkBlack),
                    ),
                    Row(
                      children: [
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: _getStatusColor(entry.status).withOpacity(0.15),
                            borderRadius: theme.borderRadiusFull,
                            border: Border.all(color: _getStatusColor(entry.status), width: 1.5),
                          ),
                          child: Text(
                            entry.status.name.toUpperCase(),
                            style: theme.labelSm.copyWith(color: _getStatusColor(entry.status)),
                          ),
                        ),
                        if (entry.flags.any((f) => f.code == 'sum_mismatch')) ...[
                          SizedBox(width: NeoComicTheme.spaceSm),
                          NeoChip(
                            label: 'SUM MISMATCH',
                            backgroundColor: theme.bubblegumPink.withOpacity(0.15),
                            textColor: theme.bubblegumPink,
                            rotation: -0.03,
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          
          SizedBox(height: NeoComicTheme.spaceLg),
          
          // Body
          Text(
            entry.body,
            style: theme.bodyLg.copyWith(color: theme.onSurface),
          ),
          
          // Fields
          if (entry.fields.isNotEmpty) ...[
            SizedBox(height: NeoComicTheme.spaceXl),
            Text('Details', style: theme.headlineMd.copyWith(color: theme.inkBlack)),
            SizedBox(height: NeoComicTheme.spaceMd),
            ...entry.fields.entries.map((e) => _DetailRow(
              theme: theme,
              label: e.key,
              value: e.value.toString(),
            )),
          ],
          
          // Tags
          if (entry.tags.isNotEmpty) ...[
            SizedBox(height: NeoComicTheme.spaceXl),
            Text('Tags', style: theme.headlineMd.copyWith(color: theme.inkBlack)),
            SizedBox(height: NeoComicTheme.spaceMd),
            Wrap(
              spacing: NeoComicTheme.spaceSm,
              runSpacing: NeoComicTheme.spaceSm,
              children: entry.tags.map((tag) => NeoChip(
                label: tag,
                backgroundColor: theme.canvasTint,
                textColor: theme.onSurfaceVariant,
              )).toList(),
            ),
          ],
          
          // Flags
          if (entry.flags.isNotEmpty) ...[
            SizedBox(height: NeoComicTheme.spaceXl),
            Text('Flags', style: theme.headlineMd.copyWith(color: theme.inkBlack)),
            SizedBox(height: NeoComicTheme.spaceMd),
            ...entry.flags.map((flag) => _FlagRow(theme: theme, flag: flag)),
          ],
          
          // Links
          if (entry.links.isNotEmpty) ...[
            SizedBox(height: NeoComicTheme.spaceXl),
            Text('Links', style: theme.headlineMd.copyWith(color: theme.inkBlack)),
            SizedBox(height: NeoComicTheme.spaceMd),
            ...entry.links.map((link) => _LinkRow(theme: theme, link: link)),
          ],
          
          // Metadata
          SizedBox(height: NeoComicTheme.spaceXl),
          Divider(color: theme.inkBlack, thickness: 2.5),
          SizedBox(height: NeoComicTheme.spaceMd),
          _DetailRow(theme: theme, label: 'Created', value: entry.createdAt.toString()),
          _DetailRow(theme: theme, label: 'Updated', value: entry.updatedAt.toString()),
          _DetailRow(theme: theme, label: 'Revision', value: entry.revision.toString()),
          if (entry.confidence != null)
            _DetailRow(theme: theme, label: 'Confidence', value: '${(entry.confidence! * 100).toStringAsFixed(0)}%'),
          if (entry.dueAt != null)
            _DetailRow(theme: theme, label: 'Due', value: entry.dueAt!.toString()),
          if (entry.cropRef != null)
            _DetailRow(theme: theme, label: 'Crop', value: entry.cropRef!),
          
          // Actions for needs_confirm
          if (entry.status == EntryStatus.needsConfirm) ...[
            SizedBox(height: NeoComicTheme.spaceXl),
            Row(
              children: [
                Expanded(
                  child: NeoButton.destructive(
                    label: 'Discard',
                    onPressed: () => _confirmEntry(context, 'discard'),
                  ),
                ),
                SizedBox(width: NeoComicTheme.spaceMd),
                Expanded(
                  child: NeoButton.primary(
                    label: 'Confirm',
                    onPressed: () => _confirmEntry(context, 'confirm'),
                  ),
                ),
              ],
            ),
          ],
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
  
  void _confirmEntry(BuildContext context, String action) {
    // TODO: Implement confirm via engine
    Navigator.pop(context);
  }
}

class _DetailRow extends StatelessWidget {
  final NeoComicTheme theme;
  final String label;
  final String value;
  
  const _DetailRow({required this.theme, required this.label, required this.value});
  
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: NeoComicTheme.spaceSm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: theme.bodyMd.copyWith(color: theme.onSurfaceVariant),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: theme.bodyMd.copyWith(color: theme.inkBlack),
            ),
          ),
        ],
      ),
    );
  }
}

class _FlagRow extends StatelessWidget {
  final NeoComicTheme theme;
  final EntryFlag flag;
  
  const _FlagRow({required this.theme, required this.flag});
  
  @override
  Widget build(BuildContext context) {
    String label;
    Color color;
    
    switch (flag.code) {
      case 'sum_mismatch':
        label = 'Sum mismatch: ${flag.data['written']} vs ${flag.data['computed']}';
        color = theme.bubblegumPink;
        break;
      case 'risk_tier_high':
        label = 'High risk';
        color = theme.sunnyMarigold;
        break;
      case 'overdue':
        label = 'Overdue ${flag.data['days']} days';
        color = theme.bubblegumPink;
        break;
      case 'low_confidence':
        label = 'Low confidence';
        color = theme.skyPop;
        break;
      default:
        label = flag.code;
        color = theme.onSurfaceVariant;
    }
    
    return NeoChip(
      label: label,
      backgroundColor: color.withOpacity(0.15),
      textColor: color,
      rotation: -0.02,
    );
  }
}

class _LinkRow extends StatelessWidget {
  final NeoComicTheme theme;
  final EntryLink link;
  
  const _LinkRow({required this.theme, required this.link});
  
  @override
  Widget build(BuildContext context) {
    return NeoChip(
      label: '${link.kind} \u2192 ${link.targetId.substring(0, 8)}...',
      backgroundColor: theme.skyPop.withOpacity(0.15),
      textColor: theme.skyPop,
    );
  }
}