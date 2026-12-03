import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../engine/brain_engine.dart';
import '../engine/mock_brain_engine.dart';
import '../models/entry.dart';
import '../models/trace.dart';
import '../models/graph.dart';
import '../models/responses.dart';

/// Provider for the BrainEngine implementation
/// Use MockBrainEngine for development, swap for real engine later
final brainEngineProvider = Provider<BrainEngine>((ref) {
  return MockBrainEngine();
});

/// Provider for initialized engine
final initializedEngineProvider = FutureProvider<BrainEngine>((ref) async {
  final engine = ref.watch(brainEngineProvider);
  await engine.initialize();
  return engine;
});

/// Stream provider for watching entries
final watchEntriesProvider = StreamProvider.family<List<Entry>, WatchEntriesParams>((ref, params) {
  final engineFuture = ref.watch(initializedEngineProvider.future);
  return Stream.fromFuture(engineFuture).asyncExpand((engine) {
    return engine.watchEntries(
      since: params.since,
      type: params.type,
      status: params.status,
      query: params.query,
      limit: params.limit,
      cursor: params.cursor,
    );
  });
});

class WatchEntriesParams {
  final String? since;
  final EntryType? type;
  final EntryStatus? status;
  final String? query;
  final int limit;
  final String? cursor;
  
  const WatchEntriesParams({
    this.since,
    this.type,
    this.status,
    this.query,
    this.limit = 50,
    this.cursor,
  });
  
  @override
  bool operator ==(Object other) =>
    identical(this, other) ||
    other is WatchEntriesParams &&
      runtimeType == other.runtimeType &&
      since == other.since &&
      type == other.type &&
      status == other.status &&
      query == other.query &&
      limit == other.limit &&
      cursor == other.cursor;
  
  @override
  int get hashCode => Object.hash(since, type, status, query, limit, cursor);
}

/// Provider for capabilities
final capabilitiesProvider = FutureProvider<Capabilities>((ref) async {
  final engine = await ref.watch(initializedEngineProvider.future);
  return engine.capabilities();
});

/// Provider for graph
final graphProvider = FutureProvider.family<GraphResponse, GraphParams>((ref, params) async {
  final engine = await ref.watch(initializedEngineProvider.future);
  return engine.getGraph(type: params.type, query: params.query, limit: params.limit);
});

class GraphParams {
  final String? type;
  final String? query;
  final int limit;
  
  const GraphParams({this.type, this.query, this.limit = 300});
  
  @override
  bool operator ==(Object other) =>
    identical(this, other) ||
    other is GraphParams &&
      runtimeType == other.runtimeType &&
      type == other.type &&
      query == other.query &&
      limit == other.limit;
  
  @override
  int get hashCode => Object.hash(type, query, limit);
}

/// Provider for runs
final runsProvider = FutureProvider.family<List<RunSummaryModel>, int>((ref, limit) async {
  final engine = await ref.watch(initializedEngineProvider.future);
  return engine.getRuns(limit: limit);
});

/// Provider for claims
final claimsProvider = FutureProvider<ClaimsResponse>((ref) async {
  final engine = await ref.watch(initializedEngineProvider.future);
  return engine.getClaims();
});

/// Provider for metrics
final metricsProvider = FutureProvider<MetricsResponse>((ref) async {
  final engine = await ref.watch(initializedEngineProvider.future);
  return engine.getMetrics();
});

/// Provider for sync status
final syncStatusProvider = FutureProvider<SyncStatusResponse>((ref) async {
  final engine = await ref.watch(initializedEngineProvider.future);
  return engine.syncStatus();
});

/// Provider for current location
final whereAmIProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final engine = await ref.watch(initializedEngineProvider.future);
  return engine.whereAmI();
});