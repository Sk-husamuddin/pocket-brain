import 'dart:async';

import '../models/entry.dart';
import '../models/trace.dart';
import '../models/graph.dart';
import '../models/responses.dart';

/// BrainEngine interface that the Flutter UI calls.
/// Both MockBrainEngine and the real engine implement this.
abstract class BrainEngine {
  /// Initialize the engine (load fixtures, connect to DB, etc.)
  Future<void> initialize();
  
  /// Stream of all entries (watches local database)
  Stream<List<Entry>> watchEntries({
    String? since,
    EntryType? type,
    EntryStatus? status,
    String? query,
    int limit = 50,
    String? cursor,
  });
  
  /// Get a single entry by ID
  Future<Entry?> getEntry(String id);
  
  /// Scan a photo/voice/text and create an entry
  Future<Entry> scan({
    required String input, // base64 image, audio path, or text
    required EntrySource source,
  });
  
  /// Capture text input directly
  Future<Entry> captureText(String text);
  
  /// Capture voice input
  Future<Entry> captureVoice(String audioPath);
  
  /// Confirm, edit, or discard a pending entry
  Future<Entry> confirm(
    String id, {
    required String action, // confirm, discard
    Map<String, dynamic>? edits,
    Map<String, String>? choose, // sum: written|computed
    bool acknowledgedCrop = false,
  });
  
  /// Snooze a reminder
  Future<void> snooze(String entryId, Duration duration);
  
  /// Get current location context
  Future<Map<String, dynamic>> whereAmI();
  
  /// Get sync status
  Future<SyncStatusResponse> syncStatus();
  
  /// Trigger sync now
  Future<SyncNowResponse> syncNow();
  
  /// Get full trace for an entry
  Future<Trace?> traceFor(String entryId);
  
  /// Get capabilities
  Future<Capabilities> capabilities();
  
  /// Get graph
  Future<GraphResponse> getGraph({
    String? type,
    String? query,
    int limit = 300,
  });
  
  /// Get runs
  Future<List<RunSummaryModel>> getRuns({int limit = 20});
  
  /// Get claims ledger
  Future<ClaimsResponse> getClaims();
  
  /// Get metrics
  Future<MetricsResponse> getMetrics();
  
  /// Assist: hub/cloud reasoning on a redacted line
  Future<AssistResponse> assist({
    required String line,
    String? context,
  });
  
  /// Get entry markdown
  Future<String> getEntryMarkdown(String id);
}