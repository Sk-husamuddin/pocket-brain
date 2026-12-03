import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../theme/neo_comic_theme.dart';
import '../widgets/neo_card.dart';
import '../widgets/neo_chip.dart';
import '../widgets/neo_button.dart';
import '../widgets/neo_bottom_sheet.dart';
import '../providers/engine_provider.dart';
import '../models/entry.dart';

/// Reminders screen showing entries with due dates
class RemindersScreen extends ConsumerWidget {
  const RemindersScreen({super.key});
  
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
                    'Reminders',
                    style: theme.headlineLg.copyWith(color: theme.inkBlack),
                  ),
                  const Spacer(),
                  NeoChip(
                    label: '3 due soon',
                    backgroundColor: theme.sunnyMarigold.withOpacity(0.15),
                    textColor: theme.sunnyMarigold,
                  ),
                ],
              ),
            ),
            
            // Filter chips
            Padding(
              padding: EdgeInsets.symmetric(horizontal: NeoComicTheme.margin),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _FilterChip(label: 'All', isSelected: true, theme: theme),
                    SizedBox(width: NeoComicTheme.spaceSm),
                    _FilterChip(label: 'Today', theme: theme),
                    SizedBox(width: NeoComicTheme.spaceSm),
                    _FilterChip(label: 'This Week', theme: theme),
                    SizedBox(width: NeoComicTheme.spaceSm),
                    _FilterChip(label: 'Overdue', theme: theme),
                    SizedBox(width: NeoComicTheme.spaceSm),
                    _FilterChip(label: 'Completed', theme: theme),
                  ],
                ),
              ),
            ),
            
            SizedBox(height: NeoComicTheme.spaceMd),
            
            // Reminders list
            Expanded(
              child: entriesAsync.when(
                data: (entries) {
                  // Filter entries with due dates
                  final reminders = entries
                      .where((e) => e.dueAt != null && !e.done)
                      .toList()
                    ..sort((a, b) => a.dueAt!.compareTo(b.dueAt!));
                  
                  if (reminders.isEmpty) {
                    return _EmptyReminders(theme: theme);
                  }
                  
                  return ListView.builder(
                    padding: EdgeInsets.only(
                      left: NeoComicTheme.margin,
                      right: NeoComicTheme.margin,
                      bottom: NeoComicTheme.captureDockOffset + NeoComicTheme.spaceXl,
                    ),
                    itemCount: reminders.length,
                    itemBuilder: (context, index) {
                      return _ReminderItem(entry: reminders[index], theme: theme);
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
                    'Error loading reminders',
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

class _FilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final NeoComicTheme theme;
  
  const _FilterChip({
    required this.label,
    this.isSelected = false,
    required this.theme,
  });
  
  @override
  Widget build(BuildContext context) {
    return NeoFilterChip(
      label: label,
      isSelected: isSelected,
      onSelected: (_) {},
    );
  }
}

class _EmptyReminders extends StatelessWidget {
  final NeoComicTheme theme;
  
  const _EmptyReminders({required this.theme});
  
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.alarm_off_rounded,
            size: 80,
            color: theme.outlineVariant,
          ),
          SizedBox(height: NeoComicTheme.spaceLg),
          Text(
            'No reminders',
            style: theme.headlineMd.copyWith(color: theme.onSurfaceVariant),
          ),
          SizedBox(height: NeoComicTheme.spaceSm),
          Text(
            'Entries with due dates will appear here',
            style: theme.bodyMd.copyWith(color: theme.onSurfaceVariant),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _ReminderItem extends StatelessWidget {
  final Entry entry;
  final NeoComicTheme theme;
  
  const _ReminderItem({required this.entry, required this.theme});
  
  @override
  Widget build(BuildContext context) {
    final category = Entry.categoryForType(entry.type);
    final isOverdue = entry.dueAt != null && entry.dueAt!.isBefore(DateTime.now());
    final dueColor = isOverdue ? theme.bubblegumPink : theme.electricLime;
    
    return CategorizedNeoCard(
      category: category,
      margin: EdgeInsets.only(bottom: NeoComicTheme.spaceMd),
      padding: EdgeInsets.all(NeoComicTheme.spaceMd),
      child: Row(
        children: [
          // Time indicator
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: dueColor.withOpacity(0.15),
              borderRadius: theme.borderRadiusLg,
              border: Border.all(color: dueColor, width: 2),
            ),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    entry.dueAt != null 
                        ? entry.dueAt!.hour.toString().padLeft(2, '0')
                        : '--',
                    style: theme.headlineLg.copyWith(color: dueColor),
                  ),
                  Text(
                    entry.dueAt != null 
                        ? entry.dueAt!.minute.toString().padLeft(2, '0')
                        : '--',
                    style: theme.bodySm.copyWith(color: dueColor),
                  ),
                ],
              ),
            ),
          ),
          
          SizedBox(width: NeoComicTheme.spaceMd),
          
          // Content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    NeoStickerBadge(
                      label: entry.type.name.toUpperCase(),
                      category: category,
                    ),
                    const Spacer(),
                    if (isOverdue)
                      NeoChip(
                        label: 'OVERDUE',
                        backgroundColor: theme.bubblegumPink.withOpacity(0.15),
                        textColor: theme.bubblegumPink,
                        rotation: -0.03,
                      ),
                  ],
                ),
                
                SizedBox(height: NeoComicTheme.spaceXs),
                
                Text(
                  entry.title,
                  style: theme.headlineMd.copyWith(color: theme.inkBlack),
                ),
                
                if (entry.body.isNotEmpty) ...[
                  SizedBox(height: NeoComicTheme.spaceXs),
                  Text(
                    entry.body,
                    style: theme.bodyMd.copyWith(color: theme.onSurfaceVariant),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                
                SizedBox(height: NeoComicTheme.spaceSm),
                
                Row(
                  children: [
                    Icon(
                      Icons.schedule_rounded,
                      size: 14,
                      color: dueColor,
                    ),
                    SizedBox(width: NeoComicTheme.spaceXs),
                    Text(
                      _formatDueDate(entry.dueAt!),
                      style: theme.bodySm.copyWith(color: dueColor, fontWeight: FontWeight.w600),
                    ),
                    if (entry.tags.isNotEmpty) ...[
                      const Spacer(),
                      ...entry.tags.take(2).map((tag) => Padding(
                        padding: EdgeInsets.only(left: NeoComicTheme.spaceXs),
                        child: NeoChip(
                          label: tag,
                          backgroundColor: theme.canvasTint,
                          textColor: theme.onSurfaceVariant,
                        ),
                      )),
                    ],
                  ],
                ),
              ],
            ),
          ),
          
          // Snooze button
          NeoButton.ghost(
            label: 'Snooze',
            onPressed: () => _showSnoozeOptions(context),
            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          ),
        ],
      ),
    );
  }
  
  String _formatDueDate(DateTime date) {
    final now = DateTime.now();
    final diff = date.difference(now);
    
    if (diff.isNegative) {
      return 'Overdue by ${(-diff.inHours)}h';
    } else if (diff.inDays == 0) {
      return 'Today ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    } else if (diff.inDays == 1) {
      return 'Tomorrow ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    } else {
      return '${date.day}/${date.month} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    }
  }
  
  void _showSnoozeOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => _SnoozeBottomSheet(entry: entry),
    );
  }
}

class _SnoozeBottomSheet extends StatelessWidget {
  final Entry entry;
  
  const _SnoozeBottomSheet({required this.entry});
  
  @override
  Widget build(BuildContext context) {
    final theme = context.neoComic;
    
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
          Container(
            margin: EdgeInsets.only(top: NeoComicTheme.spaceSm),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: theme.outlineVariant,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          
          Padding(
            padding: EdgeInsets.all(NeoComicTheme.spaceMd),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Snooze reminder',
                  style: theme.headlineMd.copyWith(color: theme.inkBlack),
                ),
                SizedBox(height: NeoComicTheme.spaceSm),
                Text(
                  'When should we remind you again?',
                  style: theme.bodyMd.copyWith(color: theme.onSurfaceVariant),
                ),
                SizedBox(height: NeoComicTheme.spaceXl),
                
                // Snooze options
                Wrap(
                  spacing: NeoComicTheme.spaceSm,
                  runSpacing: NeoComicTheme.spaceSm,
                  children: [
                    _SnoozeOption(label: '10 min', minutes: 10, theme: theme, entry: entry),
                    _SnoozeOption(label: '30 min', minutes: 30, theme: theme, entry: entry),
                    _SnoozeOption(label: '1 hour', minutes: 60, theme: theme, entry: entry),
                    _SnoozeOption(label: '3 hours', minutes: 180, theme: theme, entry: entry),
                    _SnoozeOption(label: 'Tomorrow', minutes: 24 * 60, theme: theme, entry: entry),
                    _SnoozeOption(label: 'Next week', minutes: 7 * 24 * 60, theme: theme, entry: entry),
                  ],
                ),
                
                SizedBox(height: NeoComicTheme.spaceXl),
                
                NeoButton.ghost(
                  label: 'Cancel',
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SnoozeOption extends StatelessWidget {
  final String label;
  final int minutes;
  final NeoComicTheme theme;
  final Entry entry;
  
  const _SnoozeOption({
    required this.label,
    required this.minutes,
    required this.theme,
    required this.entry,
  });
  
  @override
  Widget build(BuildContext context) {
    return NeoButton.ghost(
      label: label,
      onPressed: () {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Snoozed for $label'),
            backgroundColor: theme.electricLime,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: theme.borderRadiusMd,
              side: BorderSide(color: theme.inkBlack, width: 2.5),
            ),
          ),
        );
      },
    );
  }
}