import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../theme/neo_comic_theme.dart';
import '../widgets/neo_card.dart';
import '../widgets/neo_chip.dart';
import '../widgets/neo_button.dart';
import '../providers/engine_provider.dart';
import '../models/entry.dart';

/// Home screen showing entries list
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});
  
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.neoComic;
    final entriesAsync = ref.watch(watchEntriesProvider(const WatchEntriesParams()));
    
    return Scaffold(
      backgroundColor: theme.canvasCream,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: EdgeInsets.all(NeoComicTheme.margin),
              child: Row(
                children: [
                  Text(
                    'Pocket Brain',
                    style: theme.headlineLg.copyWith(color: theme.inkBlack),
                  ),
                  const Spacer(),
                  NeoButton.ghost(
                    label: 'Sync',
                    onPressed: () async {
                      await ref.read(initializedEngineProvider.future).then((e) => e.syncNow());
                    },
                    leadingIcon: const Icon(Icons.sync_rounded, size: 18),
                  ),
                ],
              ),
            ),
            
            // Entries list
            Expanded(
              child: entriesAsync.when(
                data: (entries) {
                  if (entries.isEmpty) {
                    return _EmptyState(theme: theme);
                  }
                  
                  return ListView.builder(
                    padding: EdgeInsets.only(
                      left: NeoComicTheme.margin,
                      right: NeoComicTheme.margin,
                      bottom: NeoComicTheme.captureDockOffset + NeoComicTheme.spaceXl,
                    ),
                    itemCount: entries.length,
                    itemBuilder: (context, index) {
                      final entry = entries[index];
                      return _EntryListItem(entry: entry, theme: theme);
                    },
                  );
                },
                loading: () => Center(
                  child: CircularProgressIndicator(
                    color: theme.electricLime,
                    strokeWidth: 3,
                  ),
                ),
                error: (e, _) => Center(
                  child: Text(
                    'Error loading entries',
                    style: theme.bodyLg.copyWith(color: theme.error),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final NeoComicTheme theme;
  
  const _EmptyState({required this.theme});
  
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.psychology_outlined,
            size: 80,
            color: theme.outlineVariant,
          ),
          SizedBox(height: NeoComicTheme.spaceLg),
          Text(
            'No entries yet',
            style: theme.headlineMd.copyWith(color: theme.onSurfaceVariant),
          ),
          SizedBox(height: NeoComicTheme.spaceSm),
          Text(
            'Capture your first thought, photo, or voice note',
            style: theme.bodyMd.copyWith(color: theme.onSurfaceVariant),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: NeoComicTheme.spaceXl),
          NeoButton.primary(
            label: 'Start Capturing',
            onPressed: () => context.go('/capture'),
            leadingIcon: const Icon(Icons.add_rounded, size: 20),
          ),
        ],
      ),
    );
  }
}

class _EntryListItem extends StatelessWidget {
  final Entry entry;
  final NeoComicTheme theme;
  
  const _EntryListItem({required this.entry, required this.theme});
  
  @override
  Widget build(BuildContext context) {
    final category = Entry.categoryForType(entry.type);
    final statusColor = _getStatusColor(entry.status);
    
    return CategorizedNeoCard(
      category: category,
      margin: EdgeInsets.only(bottom: NeoComicTheme.spaceMd),
      padding: EdgeInsets.all(NeoComicTheme.spaceMd),
      onTap: () => _showEntryDetail(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header row
          Row(
            children: [
              NeoStickerBadge(
                label: entry.type.name.toUpperCase(),
                category: category,
              ),
              const Spacer(),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.15),
                  borderRadius: theme.borderRadiusFull,
                  border: Border.all(color: statusColor, width: 1.5),
                ),
                child: Text(
                  entry.status.name.toUpperCase(),
                  style: theme.labelSm.copyWith(color: statusColor),
                ),
              ),
            ],
          ),
          
          SizedBox(height: NeoComicTheme.spaceSm),
          
          // Title
          Text(
            entry.title,
            style: theme.headlineMd.copyWith(color: theme.inkBlack),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          
          if (entry.body.isNotEmpty) ...[
            SizedBox(height: NeoComicTheme.spaceXs),
            Text(
              entry.body,
              style: theme.bodyMd.copyWith(color: theme.onSurfaceVariant),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
          
          // Tags
          if (entry.tags.isNotEmpty) ...[
            SizedBox(height: NeoComicTheme.spaceSm),
            Wrap(
              spacing: NeoComicTheme.spaceXs,
              runSpacing: NeoComicTheme.spaceXs,
              children: entry.tags.take(3).map((tag) => NeoChip(
                label: tag,
                backgroundColor: theme.canvasTint,
                textColor: theme.onSurfaceVariant,
              )).toList(),
            ),
          ],
          
          // Flags
          if (entry.flags.isNotEmpty) ...[
            SizedBox(height: NeoComicTheme.spaceSm),
            Wrap(
              spacing: NeoComicTheme.spaceXs,
              children: entry.flags.map((flag) => _buildFlagChip(flag)).toList(),
            ),
          ],
          
          // Due date
          if (entry.dueAt != null) ...[
            SizedBox(height: NeoComicTheme.spaceSm),
            Row(
              children: [
                Icon(
                  Icons.schedule_rounded,
                  size: 14,
                  color: theme.onSurfaceVariant,
                ),
                SizedBox(width: NeoComicTheme.spaceXs),
                Text(
                  _formatDueDate(entry.dueAt!),
                  style: theme.bodySm.copyWith(color: theme.onSurfaceVariant),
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
  
  Widget _buildFlagChip(EntryFlag flag) {
    Color bgColor;
    Color txtColor;
    String label;
    
    switch (flag.code) {
      case 'sum_mismatch':
        bgColor = theme.bubblegumPink.withOpacity(0.15);
        txtColor = theme.bubblegumPink;
        label = 'Sum mismatch: ${flag.data['written']} vs ${flag.data['computed']}';
        break;
      case 'risk_tier_high':
        bgColor = theme.sunnyMarigold.withOpacity(0.15);
        txtColor = theme.sunnyMarigold;
        label = 'High risk';
        break;
      case 'overdue':
        bgColor = theme.bubblegumPink.withOpacity(0.15);
        txtColor = theme.bubblegumPink;
        label = 'Overdue ${flag.data['days']} days';
        break;
      case 'low_confidence':
        bgColor = theme.skyPop.withOpacity(0.15);
        txtColor = theme.skyPop;
        label = 'Low confidence';
        break;
      default:
        bgColor = theme.outlineVariant.withOpacity(0.5);
        txtColor = theme.onSurfaceVariant;
        label = flag.code;
    }
    
    return NeoChip(
      label: label,
      backgroundColor: bgColor,
      textColor: txtColor,
    );
  }
  
  String _formatDueDate(DateTime date) {
    final now = DateTime.now();
    final diff = date.difference(now);
    
    if (diff.isNegative) {
      return 'Overdue';
    } else if (diff.inDays == 0) {
      return 'Today ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    } else if (diff.inDays == 1) {
      return 'Tomorrow';
    } else {
      return '${diff.inDays} days';
    }
  }
  
  void _showEntryDetail(BuildContext context) {
    // Navigate to entry detail screen
    context.go('/entry/${entry.id}');
  }
}