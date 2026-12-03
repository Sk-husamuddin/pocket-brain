import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../theme/neo_comic_theme.dart';
import '../widgets/neo_card.dart';
import '../widgets/neo_chip.dart';
import '../widgets/neo_button.dart';
import '../providers/engine_provider.dart';
import '../models/entry.dart';
import '../models/trace.dart';
import '../models/responses.dart';

/// Lab screen showing Agent Theatre, Glass Box, claims, metrics
class LabScreen extends ConsumerWidget {
  const LabScreen({super.key});
  
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.neoComic;
    final runsAsync = ref.watch(runsProvider(20));
    final claimsAsync = ref.watch(claimsProvider);
    final metricsAsync = ref.watch(metricsProvider);
    final capsAsync = ref.watch(capabilitiesProvider);
    
    return Scaffold(
      backgroundColor: theme.canvasCream,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // Header
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.all(NeoComicTheme.margin),
                child: Row(
                  children: [
                    Text(
                      'Lab',
                      style: theme.headlineLg.copyWith(color: theme.inkBlack),
                    ),
                    const Spacer(),
                    NeoChip(
                      label: 'v0 Mock',
                      backgroundColor: theme.skyPop.withOpacity(0.15),
                      textColor: theme.skyPop,
                    ),
                  ],
                ),
              ),
            ),
            
            // Agent Theatre - Runs
            SliverToBoxAdapter(
              child: _SectionHeader(
                theme: theme,
                title: 'Agent Theatre',
                subtitle: 'Pipeline runs',
                icon: Icons.theaters_rounded,
              ),
            ),
            
            SliverToBoxAdapter(
              child: runsAsync.when(
                data: (runs) => _RunsList(runs: runs, theme: theme),
                loading: () => _LoadingCard(theme: theme),
                error: (e, _) => _ErrorCard(theme: theme, message: 'Error loading runs'),
              ),
            ),
            
            SliverToBoxAdapter(child: SizedBox(height: NeoComicTheme.spaceXl)),
            
            // Glass Box Viewer - Claims
            SliverToBoxAdapter(
              child: _SectionHeader(
                theme: theme,
                title: 'Glass Box',
                subtitle: 'Claims ledger',
                icon: Icons.science_rounded,
              ),
            ),
            
            SliverToBoxAdapter(
              child: claimsAsync.when(
                data: (claims) => _ClaimsList(claims: claims.items, theme: theme),
                loading: () => _LoadingCard(theme: theme),
                error: (e, _) => _ErrorCard(theme: theme, message: 'Error loading claims'),
              ),
            ),
            
            SliverToBoxAdapter(child: SizedBox(height: NeoComicTheme.spaceXl)),
            
            // Metrics
            SliverToBoxAdapter(
              child: _SectionHeader(
                theme: theme,
                title: 'Judge Dashboard',
                subtitle: 'Measured metrics',
                icon: Icons.bar_chart_rounded,
              ),
            ),
            
            SliverToBoxAdapter(
              child: metricsAsync.when(
                data: (metrics) => _MetricsCard(metrics: metrics, theme: theme),
                loading: () => _LoadingCard(theme: theme),
                error: (e, _) => _ErrorCard(theme: theme, message: 'Error loading metrics'),
              ),
            ),
            
            SliverToBoxAdapter(child: SizedBox(height: NeoComicTheme.spaceXl)),
            
            // Capabilities
            SliverToBoxAdapter(
              child: _SectionHeader(
                theme: theme,
                title: 'Capabilities',
                subtitle: 'Feature flags',
                icon: Icons.settings_rounded,
              ),
            ),
            
            SliverToBoxAdapter(
              child: capsAsync.when(
                data: (caps) => _CapabilitiesCard(caps: caps, theme: theme),
                loading: () => _LoadingCard(theme: theme),
                error: (e, _) => _ErrorCard(theme: theme, message: 'Error loading capabilities'),
              ),
            ),
            
            SliverPadding(
              padding: EdgeInsets.only(bottom: NeoComicTheme.captureDockOffset + NeoComicTheme.spaceXl),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final NeoComicTheme theme;
  final String title;
  final String subtitle;
  final IconData icon;
  
  const _SectionHeader({
    required this.theme,
    required this.title,
    required this.subtitle,
    required this.icon,
  });
  
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        NeoComicTheme.margin,
        NeoComicTheme.spaceLg,
        NeoComicTheme.margin,
        NeoComicTheme.spaceMd,
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: theme.electricLime.withOpacity(0.15),
              borderRadius: theme.borderRadiusMd,
              border: Border.all(color: theme.electricLime, width: 2),
            ),
            child: Icon(icon, color: theme.electricLime, size: 20),
          ),
          SizedBox(width: NeoComicTheme.spaceMd),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: theme.headlineMd.copyWith(color: theme.inkBlack)),
              Text(subtitle, style: theme.bodySm.copyWith(color: theme.onSurfaceVariant)),
            ],
          ),
        ],
      ),
    );
  }
}

class _RunsList extends StatelessWidget {
  final List<RunSummaryModel> runs;
  final NeoComicTheme theme;
  
  const _RunsList({required this.runs, required this.theme});
  
  @override
  Widget build(BuildContext context) {
    if (runs.isEmpty) {
      return _EmptyCard(theme: theme, message: 'No runs yet');
    }
    
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.symmetric(horizontal: NeoComicTheme.margin),
      itemCount: runs.length,
      itemBuilder: (context, index) {
        final run = runs[index];
        return _RunItem(run: run, theme: theme);
      },
    );
  }
}

class _RunItem extends StatelessWidget {
  final RunSummaryModel run;
  final NeoComicTheme theme;
  
  const _RunItem({required this.run, required this.theme});
  
  @override
  Widget build(BuildContext context) {
    return NeoCard(
      margin: EdgeInsets.only(bottom: NeoComicTheme.spaceMd),
      padding: EdgeInsets.all(NeoComicTheme.spaceMd),
      child: Row(
        children: [
          // Status indicator
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: run.flagged 
                  ? theme.sunnyMarigold.withOpacity(0.15)
                  : theme.electricLime.withOpacity(0.15),
              borderRadius: theme.borderRadiusLg,
              border: Border.all(
                color: run.flagged ? theme.sunnyMarigold : theme.electricLime,
                width: 2,
              ),
            ),
            child: Center(
              child: Icon(
                run.flagged ? Icons.warning_amber_rounded : Icons.check_circle_rounded,
                color: run.flagged ? theme.sunnyMarigold : theme.electricLime,
                size: 24,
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
                    Text(
                      run.title,
                      style: theme.bodyLg.copyWith(color: theme.inkBlack),
                    ),
                    const Spacer(),
                    NeoChip(
                      label: run.flagged ? 'FLAGGED' : 'CLEAR',
                      backgroundColor: run.flagged 
                          ? theme.sunnyMarigold.withOpacity(0.15)
                          : theme.electricLime.withOpacity(0.15),
                      textColor: run.flagged ? theme.sunnyMarigold : theme.electricLime,
                    ),
                  ],
                ),
                SizedBox(height: NeoComicTheme.spaceXs),
                Text(
                  'Run ID: ${run.runId.substring(0, 8)}... • ${run.totalMs}ms • ${run.decisionAction}',
                  style: theme.bodySm.copyWith(color: theme.onSurfaceVariant),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ClaimsList extends StatelessWidget {
  final List<Claim> claims;
  final NeoComicTheme theme;
  
  const _ClaimsList({required this.claims, required this.theme});
  
  @override
  Widget build(BuildContext context) {
    if (claims.isEmpty) {
      return _EmptyCard(theme: theme, message: 'No claims yet');
    }
    
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.symmetric(horizontal: NeoComicTheme.margin),
      itemCount: claims.length,
      itemBuilder: (context, index) {
        final claim = claims[index];
        return _ClaimItem(claim: claim, theme: theme);
      },
    );
  }
}

class _ClaimItem extends StatelessWidget {
  final Claim claim;
  final NeoComicTheme theme;
  
  const _ClaimItem({required this.claim, required this.theme});
  
  @override
  Widget build(BuildContext context) {
    Color statusColor;
    String statusLabel;
    
    switch (claim.status) {
      case 'pass':
        statusColor = theme.electricLime;
        statusLabel = 'PASS';
        break;
      case 'fail':
        statusColor = theme.bubblegumPink;
        statusLabel = 'FAIL';
        break;
      default:
        statusColor = theme.onSurfaceVariant;
        statusLabel = 'NOT TESTED';
    }
    
    return NeoCard(
      margin: EdgeInsets.only(bottom: NeoComicTheme.spaceMd),
      padding: EdgeInsets.all(NeoComicTheme.spaceMd),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  claim.claim,
                  style: theme.bodyLg.copyWith(color: theme.inkBlack),
                ),
              ),
              NeoChip(
                label: statusLabel,
                backgroundColor: statusColor.withOpacity(0.15),
                textColor: statusColor,
              ),
            ],
          ),
          SizedBox(height: NeoComicTheme.spaceSm),
          Row(
            children: [
              NeoChip(
                label: claim.mode.toUpperCase(),
                backgroundColor: theme.skyPop.withOpacity(0.15),
                textColor: theme.skyPop,
              ),
              SizedBox(width: NeoComicTheme.spaceSm),
              Text(
                'Ref: ${claim.testRef}',
                style: theme.bodySm.copyWith(color: theme.onSurfaceVariant),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MetricsCard extends StatelessWidget {
  final MetricsResponse metrics;
  final NeoComicTheme theme;
  
  const _MetricsCard({required this.metrics, required this.theme});
  
  @override
  Widget build(BuildContext context) {
    if (!metrics.measured) {
      return NeoCard(
        margin: EdgeInsets.symmetric(horizontal: NeoComicTheme.margin),
        padding: EdgeInsets.all(NeoComicTheme.spaceLg),
        child: Column(
          children: [
            Icon(
              Icons.analytics_outlined,
              size: 48,
              color: theme.outlineVariant,
            ),
            SizedBox(height: NeoComicTheme.spaceMd),
            Text(
              'No metrics measured yet',
              style: theme.headlineMd.copyWith(color: theme.onSurfaceVariant),
            ),
            SizedBox(height: NeoComicTheme.spaceSm),
            Text(
              'Run the golden dataset to generate metrics',
              style: theme.bodyMd.copyWith(color: theme.onSurfaceVariant),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }
    
    return NeoCard(
      margin: EdgeInsets.symmetric(horizontal: NeoComicTheme.margin),
      padding: EdgeInsets.all(NeoComicTheme.spaceMd),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(child: _MetricItem(label: 'Zero-tap Rate', value: '${(metrics.zeroTapRate! * 100).toStringAsFixed(1)}%', theme: theme)),
              Expanded(child: _MetricItem(label: 'Clashes Caught', value: '${metrics.clashesCaught}', theme: theme)),
              Expanded(child: _MetricItem(label: 'Silent Failures', value: '${metrics.silentFailures}', theme: theme)),
            ],
          ),
          SizedBox(height: NeoComicTheme.spaceMd),
          Row(
            children: [
              Expanded(child: _MetricItem(label: 'Latency P50', value: '${metrics.latencyMs['p50']}ms', theme: theme)),
              Expanded(child: _MetricItem(label: 'Latency P95', value: '${metrics.latencyMs['p95']}ms', theme: theme)),
              Expanded(child: _MetricItem(label: 'Suggestions', value: '${(metrics.suggestionsAcceptedRate! * 100).toStringAsFixed(1)}%', theme: theme)),
            ],
          ),
        ],
      ),
    );
  }
}

class _MetricItem extends StatelessWidget {
  final String label;
  final String value;
  final NeoComicTheme theme;
  
  const _MetricItem({required this.label, required this.value, required this.theme});
  
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: theme.headlineLg.copyWith(color: theme.electricLime),
        ),
        SizedBox(height: NeoComicTheme.spaceXs),
        Text(
          label,
          style: theme.bodySm.copyWith(color: theme.onSurfaceVariant),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _CapabilitiesCard extends StatelessWidget {
  final Capabilities caps;
  final NeoComicTheme theme;
  
  const _CapabilitiesCard({required this.caps, required this.theme});
  
  @override
  Widget build(BuildContext context) {
    return NeoCard(
      margin: EdgeInsets.symmetric(horizontal: NeoComicTheme.margin),
      padding: EdgeInsets.all(NeoComicTheme.spaceMd),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('Mode: ', style: theme.bodyMd.copyWith(color: theme.onSurfaceVariant)),
              Text(caps.mode.toUpperCase(), style: theme.labelMd.copyWith(color: theme.electricLime)),
              const Spacer(),
              Text('Contract: ', style: theme.bodyMd.copyWith(color: theme.onSurfaceVariant)),
              Text(caps.contract, style: theme.labelMd.copyWith(color: theme.inkBlack)),
            ],
          ),
          SizedBox(height: NeoComicTheme.spaceLg),
          Text('Features', style: theme.labelMd.copyWith(color: theme.inkBlack)),
          SizedBox(height: NeoComicTheme.spaceMd),
          Wrap(
            spacing: NeoComicTheme.spaceSm,
            runSpacing: NeoComicTheme.spaceSm,
            children: caps.features.toJson().entries.map((e) => NeoFilterChip(
              label: e.key,
              isSelected: e.value as bool,
              onSelected: (_) {},
              selectedColor: e.value as bool ? theme.electricLime : null,
            )).toList(),
          ),
        ],
      ),
    );
  }
}

class _EmptyCard extends StatelessWidget {
  final NeoComicTheme theme;
  final String message;
  
  const _EmptyCard({required this.theme, required this.message});
  
  @override
  Widget build(BuildContext context) {
    return NeoCard(
      margin: EdgeInsets.symmetric(horizontal: NeoComicTheme.margin),
      padding: EdgeInsets.all(NeoComicTheme.spaceLg),
      child: Center(
        child: Text(
          message,
          style: theme.bodyMd.copyWith(color: theme.onSurfaceVariant),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}

class _LoadingCard extends StatelessWidget {
  final NeoComicTheme theme;
  
  const _LoadingCard({required this.theme});
  
  @override
  Widget build(BuildContext context) {
    return NeoCard(
      margin: EdgeInsets.symmetric(horizontal: NeoComicTheme.margin),
      padding: EdgeInsets.all(NeoComicTheme.spaceLg),
      child: Center(
        child: CircularProgressIndicator(
          color: theme.electricLime,
          strokeWidth: 3,
        ),
      ),
    );
  }
}

class _ErrorCard extends StatelessWidget {
  final NeoComicTheme theme;
  final String message;
  
  const _ErrorCard({required this.theme, required this.message});
  
  @override
  Widget build(BuildContext context) {
    return NeoCard(
      margin: EdgeInsets.symmetric(horizontal: NeoComicTheme.margin),
      padding: EdgeInsets.all(NeoComicTheme.spaceLg),
      borderColor: theme.error,
      backgroundColor: theme.error.withOpacity(0.05),
      child: Center(
        child: Text(
          message,
          style: theme.bodyMd.copyWith(color: theme.error),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}