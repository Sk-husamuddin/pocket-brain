import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../theme/neo_comic_theme.dart';
import '../widgets/neo_card.dart';
import '../widgets/neo_button.dart';
import '../providers/engine_provider.dart';

/// Map screen showing "Where am I" location
class MapScreen extends ConsumerWidget {
  const MapScreen({super.key});
  
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.neoComic;
    final whereAmIAsync = ref.watch(whereAmIProvider);
    
    return Scaffold(
      backgroundColor: theme.canvasCream,
      body: SafeArea(
        child: whereAmIAsync.when(
          data: (location) => _MapContent(location: location, theme: theme),
          loading: () => Center(
            child: CircularProgressIndicator(
              color: theme.electricLime,
              strokeWidth: 3,
            ),
          ),
          error: (e, _) => Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.location_off_rounded,
                  size: 64,
                  color: theme.outlineVariant,
                ),
                SizedBox(height: NeoComicTheme.spaceLg),
                Text(
                  'Location unavailable',
                  style: theme.headlineMd.copyWith(color: theme.onSurfaceVariant),
                ),
                SizedBox(height: NeoComicTheme.spaceSm),
                NeoButton.primary(
                  label: 'Retry',
                  onPressed: () => ref.invalidate(whereAmIProvider),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MapContent extends StatelessWidget {
  final Map<String, dynamic> location;
  final NeoComicTheme theme;
  
  const _MapContent({required this.location, required this.theme});
  
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(NeoComicTheme.margin),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Text(
            'Where am I?',
            style: theme.headlineLg.copyWith(color: theme.inkBlack),
          ),
          SizedBox(height: NeoComicTheme.spaceXs),
          Text(
            'Current location context',
            style: theme.bodyMd.copyWith(color: theme.onSurfaceVariant),
          ),
          SizedBox(height: NeoComicTheme.spaceXl),
          
          // Location card
          CategorizedNeoCard(
            category: 'system',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: theme.skyPop,
                        shape: BoxShape.circle,
                        border: Border.all(color: theme.inkBlack, width: 2.5),
                      ),
                      child: Icon(
                        Icons.location_on_rounded,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                    SizedBox(width: NeoComicTheme.spaceMd),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            location['placeName'] ?? 'Current Location',
                            style: theme.headlineMd.copyWith(color: theme.inkBlack),
                          ),
                          Text(
                            location['address'] ?? 'Address unknown',
                            style: theme.bodyMd.copyWith(color: theme.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: NeoComicTheme.spaceLg),
                Divider(color: theme.inkBlack, thickness: 2.5),
                SizedBox(height: NeoComicTheme.spaceLg),
                _InfoRow(
                  theme: theme,
                  icon: Icons.gps_fixed_rounded,
                  label: 'Coordinates',
                  value: '${location['latitude']?.toStringAsFixed(4) ?? 'N/A'}, ${location['longitude']?.toStringAsFixed(4) ?? 'N/A'}',
                ),
                SizedBox(height: NeoComicTheme.spaceMd),
                _InfoRow(
                  theme: theme,
                  icon: Icons.map_rounded,
                  label: 'Nearby places',
                  value: 'PVP Square Mall, MG Road',
                ),
              ],
            ),
          ),
          
          SizedBox(height: NeoComicTheme.spaceXl),
          
          // Action buttons
          Row(
            children: [
              Expanded(
                child: NeoButton.primary(
                  label: 'Save as Place',
                  onPressed: () {},
                  leadingIcon: const Icon(Icons.add_location_alt_rounded, size: 18),
                ),
              ),
              SizedBox(width: NeoComicTheme.spaceMd),
              Expanded(
                child: NeoButton.secondary(
                  label: 'Share Location',
                  onPressed: () {},
                  leadingIcon: const Icon(Icons.share_rounded, size: 18),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final NeoComicTheme theme;
  final IconData icon;
  final String label;
  final String value;
  
  const _InfoRow({
    required this.theme,
    required this.icon,
    required this.label,
    required this.value,
  });
  
  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: theme.canvasTint,
            borderRadius: theme.borderRadiusMd,
            border: Border.all(color: theme.outline, width: 1.5),
          ),
          child: Icon(icon, color: theme.inkBlack, size: 18),
        ),
        SizedBox(width: NeoComicTheme.spaceMd),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: theme.labelSm.copyWith(color: theme.onSurfaceVariant),
              ),
              Text(
                value,
                style: theme.bodyMd.copyWith(color: theme.inkBlack),
              ),
            ],
          ),
        ),
      ],
    );
  }
}