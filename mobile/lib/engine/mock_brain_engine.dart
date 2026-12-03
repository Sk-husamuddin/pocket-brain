import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/services.dart' show rootBundle;

import 'brain_engine.dart';
import '../models/entry.dart';
import '../models/trace.dart';
import '../models/graph.dart';
import '../models/responses.dart';

/// Mock BrainEngine that reads fixtures from /contract/fixtures
/// with configurable 300-1500ms delays to simulate real processing
class MockBrainEngine implements BrainEngine {
  static final MockBrainEngine _instance = MockBrainEngine._internal();
  
  factory MockBrainEngine() => _instance;
  
  MockBrainEngine._internal();
  
  List<Entry> _entries = [];
  GraphResponse? _graph;
  List<RunSummaryModel> _runs = [];
  Map<String, Trace> _traces = {};
  Capabilities? _capabilities;
  SyncStatusResponse? _syncStatus;
  ClaimsResponse? _claims;
  MetricsResponse? _metrics;
  bool _initialized = false;
  
  final Random _random = Random();
  
  /// Initialize by loading fixtures
  Future<void> initialize() async {
    if (_initialized) return;
    
    await _loadFixtures();
    _initialized = true;
  }
  
  Future<void> _loadFixtures() async {
    try {
      // Load entries
      final entriesJson = await rootBundle.loadString('contract/fixtures/entries.json');
      final entriesList = json.decode(entriesJson) as List;
      _entries = entriesList.map((e) => Entry.fromJson(e)).toList();
      
      // Load graph
      final graphJson = await rootBundle.loadString('contract/fixtures/graph.json');
      _graph = GraphResponse.fromJson(json.decode(graphJson));
      
      // Load runs
      final runsJson = await rootBundle.loadString('contract/fixtures/runs.json');
      final runsList = json.decode(runsJson) as List;
      _runs = runsList.map((r) => RunSummaryModel.fromJson(r)).toList();
      
      // Load traces
      final tracesJson = await rootBundle.loadString('contract/fixtures/traces.json');
      final tracesMap = json.decode(tracesJson) as Map<String, dynamic>;
      _traces = tracesMap.map((k, v) => MapEntry(k, Trace.fromJson(v)));
      
      // Load capabilities
      final capsJson = await rootBundle.loadString('contract/fixtures/capabilities.json');
      _capabilities = Capabilities.fromJson(json.decode(capsJson));
      
      // Load sync status
      final syncJson = await rootBundle.loadString('contract/fixtures/sync_status.json');
      _syncStatus = SyncStatusResponse.fromJson(json.decode(syncJson));
      
      // Load claims
      final claimsJson = await rootBundle.loadString('contract/fixtures/claims.json');
      _claims = ClaimsResponse.fromJson(json.decode(claimsJson));
      
      // Load metrics
      final metricsJson = await rootBundle.loadString('contract/fixtures/metrics.json');
      _metrics = MetricsResponse.fromJson(json.decode(metricsJson));
    } catch (e) {
      // Fallback to empty data if fixtures not found
      _entries = [];
      _graph = GraphResponse(nodes: [], edges: [], total: 0, capped: false);
      _runs = [];
      _traces = {};
      _capabilities = Capabilities(
        contract: 'v0',
        mode: 'mock',
        serverTime: DateTime.now(),
        features: Features(
          ocrOnDevice: true,
          agentLoop: true,
          mathInvariants: true,
          cloudAssist: false,
          whereAmI: true,
          khata: true,
          vaultSync: true,
          speechTranscribe: true,
          pokedex: false,
          stageImages: true,
        ),
      );
      _syncStatus = SyncStatusResponse(
        mode: 'mock',
        outboxWaiting: 0,
        cloudEnabled: false,
      );
      _claims = ClaimsResponse(asOf: DateTime.now(), items: []);
      _metrics = MetricsResponse(
        asOf: DateTime.now(),
        device: 'Galaxy M15',
        nTraces: 0,
        measured: false,
        latencyMs: {'p50': null, 'p95': null},
      );
    }
  }
  
  /// Simulate processing delay (300-1500ms)
  Future<void> _delay() async {
    final ms = 300 + _random.nextInt(1200);
    await Future.delayed(Duration(milliseconds: ms));
  }
  
  @override
  Stream<List<Entry>> watchEntries({
    String? since,
    EntryType? type,
    EntryStatus? status,
    String? query,
    int limit = 50,
    String? cursor,
  }) {
    return Stream.periodic(const Duration(milliseconds: 500), (_) {
      var filtered = List<Entry>.from(_entries);
      
      if (since != null) {
        final sinceDate = DateTime.parse(since);
        filtered = filtered.where((e) => e.updatedAt.isAfter(sinceDate)).toList();
      }
      
      if (type != null) {
        filtered = filtered.where((e) => e.type == type).toList();
      }
      
      if (status != null) {
        filtered = filtered.where((e) => e.status == status).toList();
      }
      
      if (query != null && query.isNotEmpty) {
        final q = query.toLowerCase();
        filtered = filtered.where((e) =>
          e.title.toLowerCase().contains(q) ||
          e.body.toLowerCase().contains(q) ||
          e.tags.any((t) => t.toLowerCase().contains(q))
        ).toList();
      }
      
      // Sort by updatedAt desc
      filtered.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
      
      // Apply cursor (simple offset for mock)
      final offset = int.tryParse(cursor ?? '0') ?? 0;
      final paginated = filtered.skip(offset).take(limit).toList();
      
      return paginated;
    }).asBroadcastStream();
  }
  
  @override
  Future<Entry?> getEntry(String id) async {
    await _delay();
    try {
      return _entries.firstWhere((e) => e.id == id);
    } catch (_) {
      return null;
    }
  }
  
  @override
  Future<Entry> scan({
    required String input,
    required EntrySource source,
  }) async {
    await _delay();
    
    // Create a mock entry based on input
    final id = 'mock_${DateTime.now().millisecondsSinceEpoch}';
    final type = _guessType(input);
    
    // Add sum_mismatch flag for math entries
    final flags = <EntryFlag>[];
    if (type == EntryType.math) {
      flags.add(EntryFlag(code: 'sum_mismatch', data: {'written': 230, 'computed': 225}));
    }
    if (type == EntryType.tablet || type == EntryType.khata) {
      flags.add(EntryFlag(code: 'risk_tier_high', data: {'reason': 'High risk entry type'}));
    }
    
    final entry = Entry(
      id: id,
      type: type,
      title: _generateTitle(input, type),
      body: input,
      fields: _generateFields(input, type),
      tags: _generateTags(input, type),
      source: source,
      status: type == EntryType.tablet || type == EntryType.khata || type == EntryType.math
          ? EntryStatus.needsConfirm
          : EntryStatus.saved,
      riskTier: type == EntryType.tablet || type == EntryType.khata || type == EntryType.math
          ? RiskTier.high
          : RiskTier.low,
      confidence: 0.85 + _random.nextDouble() * 0.1,
      flags: flags,
      dueAt: type == EntryType.schedule ? DateTime.now().add(const Duration(hours: 1)) : null,
      done: false,
      cropRef: source == EntrySource.photo ? 'crop_$id.jpg' : null,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      revision: 1,
      links: [],
    );
    
    // Add to entries list so it can be confirmed later
    _entries.add(entry);
    
    return entry;
  }
  
  @override
  Future<Entry> captureText(String text) async {
    return scan(input: text, source: EntrySource.text);
  }
  
  @override
  Future<Entry> captureVoice(String audioPath) async {
    return scan(input: audioPath, source: EntrySource.voice);
  }
  
  @override
  Future<Entry> confirm(
    String id, {
    required String action,
    Map<String, dynamic>? edits,
    Map<String, String>? choose,
    bool acknowledgedCrop = false,
  }) async {
    await _delay();
    
    final index = _entries.indexWhere((e) => e.id == id);
    if (index == -1) {
      throw Exception('Entry not found: $id');
    }
    
    final entry = _entries[index];
    
    // Validate high-risk entry requires acknowledged_crop
    if (entry.riskTier == RiskTier.high && action == 'confirm') {
      if (!acknowledgedCrop) {
        throw Exception('High-risk entry requires acknowledged_crop=true');
      }
    }
    
    // Validate sum_mismatch requires choose.sum
    if (entry.hasSumMismatch && action == 'confirm') {
      if (choose == null || choose['sum'] == null) {
        throw Exception('Sum mismatch requires choose.sum');
      }
    }
    
    final updatedEntry = entry.copyWith(
      title: edits?['title'] as String?,
      fields: edits?['fields'] as Map<String, dynamic>?,
      status: action == 'confirm' ? EntryStatus.saved : EntryStatus.discarded,
      revision: entry.revision + 1,
      updatedAt: DateTime.now(),
    );
    
    _entries[index] = updatedEntry;
    return updatedEntry;
  }
  
  @override
  Future<void> snooze(String entryId, Duration duration) async {
    await _delay();
    // Mock implementation
  }
  
  @override
  Future<Map<String, dynamic>> whereAmI() async {
    await _delay();
    return {
      'latitude': 16.5062,
      'longitude': 80.6480,
      'address': 'Vijayawada, Andhra Pradesh, India',
      'placeName': 'PVP Square Mall',
    };
  }
  
  @override
  Future<SyncStatusResponse> syncStatus() async {
    await _delay();
    return _syncStatus ?? SyncStatusResponse(
      mode: 'mock',
      outboxWaiting: 0,
      cloudEnabled: false,
    );
  }
  
  @override
  Future<SyncNowResponse> syncNow() async {
    await _delay();
    return SyncNowResponse(ok: true, message: 'Sync initiated (mock mode)');
  }
  
  @override
  Future<Trace?> traceFor(String entryId) async {
    await _delay();
    
    // Find trace for this entry
    for (final trace in _traces.values) {
      if (trace.entryId == entryId) {
        return trace;
      }
    }
    return null;
  }
  
  @override
  Future<Capabilities> capabilities() async {
    await _delay();
    return _capabilities ?? Capabilities(
      contract: 'v0',
      mode: 'mock',
      serverTime: DateTime.now(),
      features: Features(
        ocrOnDevice: true,
        agentLoop: true,
        mathInvariants: true,
        cloudAssist: false,
        whereAmI: true,
        khata: true,
        vaultSync: true,
        speechTranscribe: true,
        pokedex: false,
        stageImages: true,
      ),
    );
  }
  
  @override
  Future<GraphResponse> getGraph({
    String? type,
    String? query,
    int limit = 300,
  }) async {
    await _delay();
    
    if (_graph == null) {
      return GraphResponse(nodes: [], edges: [], total: 0, capped: false);
    }
    
    var nodes = List<GraphNode>.from(_graph!.nodes);
    
    if (type != null) {
      nodes = nodes.where((n) => n.type == type).toList();
    }
    
    if (query != null && query.isNotEmpty) {
      final q = query.toLowerCase();
      nodes = nodes.where((n) => n.label.toLowerCase().contains(q)).toList();
    }
    
    nodes = nodes.take(limit).toList();
    final nodeIds = nodes.map((n) => n.id).toSet();
    final edges = _graph!.edges.where((e) => 
      nodeIds.contains(e.source) && nodeIds.contains(e.target)
    ).toList();
    
    return GraphResponse(
      nodes: nodes,
      edges: edges,
      total: _graph!.total,
      capped: _graph!.capped,
    );
  }
  
  @override
  Future<List<RunSummaryModel>> getRuns({int limit = 20}) async {
    await _delay();
    return _runs.take(limit).toList();
  }
  
  @override
  Future<ClaimsResponse> getClaims() async {
    await _delay();
    return _claims ?? ClaimsResponse(asOf: DateTime.now(), items: []);
  }
  
  @override
  Future<MetricsResponse> getMetrics() async {
    await _delay();
    return _metrics ?? MetricsResponse(
      asOf: DateTime.now(),
      device: 'Galaxy M15',
      nTraces: 0,
      measured: false,
      latencyMs: {'p50': null, 'p95': null},
    );
  }
  
  @override
  Future<AssistResponse> assist({
    required String line,
    String? context,
  }) async {
    await _delay();
    
    final lineLower = line.toLowerCase();
    Map<String, dynamic> suggestion;
    double confidence;
    
    if (lineLower.contains('milk') || lineLower.contains('buy')) {
      suggestion = {'type': 'todo', 'fields': {'title': 'Buy milk'}};
      confidence = 0.88;
    } else if (lineLower.contains('meeting') || lineLower.contains('standup')) {
      suggestion = {
        'type': 'schedule',
        'fields': {'title': 'Team standup', 'due_at': DateTime.now().add(const Duration(days: 1)).toIso8601String()},
      };
      confidence = 0.92;
    } else if (lineLower.contains('azithromycin') || lineLower.contains('paracetamol')) {
      suggestion = {'type': 'tablet', 'fields': {'drug': 'Azithromycin', 'dose': '500 mg'}};
      confidence = 0.94;
    } else if (lineLower.contains('ravi') && (lineLower.contains('lent') || lineLower.contains('repaid') || lineLower.contains('owes'))) {
      suggestion = {'type': 'khata', 'fields': {'person': 'Ravi', 'amount': 4200, 'direction': 'lent'}};
      confidence = 0.95;
    } else if (lineLower.contains('+') || lineLower.contains('-') || lineLower.contains('*') || lineLower.contains('/')) {
      suggestion = {'type': 'math', 'fields': {'expression': line}};
      confidence = 0.90;
    } else if (lineLower.contains('mall') || lineLower.contains('place') || lineLower.contains('address')) {
      suggestion = {'type': 'place', 'fields': {'address': 'Vijayawada'}};
      confidence = 0.85;
    } else {
      suggestion = {'type': 'idea', 'fields': {'title': line.substring(0, min(50, line.length))}};
      confidence = 0.75;
    }
    
    return AssistResponse(suggestion: suggestion, confidence: confidence);
  }
  
  @override
  Future<String> getEntryMarkdown(String id) async {
    await _delay();
    
    final entry = await getEntry(id);
    if (entry == null) throw Exception('Entry not found');
    
    final buffer = StringBuffer();
    buffer.writeln('---');
    buffer.writeln('id: "${entry.id}"');
    buffer.writeln('type: ${entry.type.name}');
    buffer.writeln('title: "${entry.title}"');
    buffer.writeln('body: "${entry.body}"');
    buffer.writeln('tags: ${entry.tags}');
    buffer.writeln('source: ${entry.source.name}');
    buffer.writeln('status: ${entry.status.name}');
    buffer.writeln('risk_tier: ${entry.riskTier.name}');
    
    if (entry.confidence != null) {
      buffer.writeln('confidence: ${entry.confidence}');
    }
    
    if (entry.dueAt != null) {
      buffer.writeln('due_at: "${entry.dueAt!.toIso8601String()}"');
    }
    
    buffer.writeln('done: ${entry.done.toString().toLowerCase()}');
    buffer.writeln('crop_ref: ${entry.cropRef ?? "null"}');
    buffer.writeln('created_at: "${entry.createdAt.toIso8601String()}"');
    buffer.writeln('updated_at: "${entry.updatedAt.toIso8601String()}"');
    buffer.writeln('revision: ${entry.revision}');
    buffer.writeln('---');
    buffer.writeln('');
    buffer.writeln('# ${entry.title}');
    buffer.writeln(entry.body);
    
    return buffer.toString();
  }
  
  EntryType _guessType(String input) {
    final lower = input.toLowerCase();
    
    if (lower.contains('azithromycin') || lower.contains('paracetamol') || lower.contains('tablet') || lower.contains('mg') || lower.contains('dose')) {
      return EntryType.tablet;
    }
    if (lower.contains('ravi') && (lower.contains('lent') || lower.contains('repaid') || lower.contains('owes') || lower.contains('khata'))) {
      return EntryType.khata;
    }
    if (lower.contains('+') || lower.contains('-') || lower.contains('*') || lower.contains('/') || lower.contains('=') || lower.contains('sum') || lower.contains('total')) {
      return EntryType.math;
    }
    if (lower.contains('meeting') || lower.contains('standup') || lower.contains('at ') || lower.contains('pm') || lower.contains('am') || lower.contains('schedule')) {
      return EntryType.schedule;
    }
    if (lower.contains('mall') || lower.contains('place') || lower.contains('address') || lower.contains('vijayawada')) {
      return EntryType.place;
    }
    if (lower.contains('phone') || lower.contains('samsung') || lower.contains('device') || lower.contains('laptop')) {
      return EntryType.thing;
    }
    if (lower.contains('idea') || lower.contains('think') || lower.contains('concept') || lower.contains('app') || lower.contains('project')) {
      return EntryType.idea;
    }
    if (lower.contains('todo') || lower.contains('buy') || lower.contains('task') || lower.contains('do ') || lower.contains('need')) {
      return EntryType.todo;
    }
    
    return EntryType.unsure;
  }
  
  String _generateTitle(String input, EntryType type) {
    switch (type) {
      case EntryType.tablet:
        if (input.toLowerCase().contains('azithromycin')) return 'Azithromycin 500mg';
        if (input.toLowerCase().contains('paracetamol')) return 'Paracetamol 500mg';
        return 'Medication';
      case EntryType.khata:
        return 'Khata Entry';
      case EntryType.math:
        return 'Math Calculation';
      case EntryType.schedule:
        return 'Scheduled Event';
      case EntryType.place:
        return 'Place';
      case EntryType.thing:
        return 'Thing';
      case EntryType.idea:
        return 'Idea';
      case EntryType.todo:
        return 'Task';
      default:
        return 'Entry';
    }
  }
  
  Map<String, dynamic> _generateFields(String input, EntryType type) {
    switch (type) {
      case EntryType.tablet:
        return {
          'drug': input.toLowerCase().contains('azithromycin') ? 'Azithromycin' : 'Paracetamol',
          'dose': '500 mg',
          'times': ['08:00'],
          'days': 5,
        };
      case EntryType.khata:
        return {
          'person': 'Ravi',
          'amount': 4200,
          'direction': 'lent',
        };
      case EntryType.math:
        return {
          'expression': input,
          'written_total': 230,
          'computed_total': 225,
        };
      case EntryType.schedule:
        return {
          'due_at': DateTime.now().add(const Duration(hours: 1)).toIso8601String(),
          'duration_min': 30,
        };
      case EntryType.place:
        return {
          'address': 'Vijayawada, Andhra Pradesh',
          'latitude': 16.5062,
          'longitude': 80.6480,
        };
      case EntryType.thing:
        return {
          'category': 'electronics',
          'brand': 'Samsung',
        };
      default:
        return {};
    }
  }
  
  List<String> _generateTags(String input, EntryType type) {
    switch (type) {
      case EntryType.tablet:
        return ['medication'];
      case EntryType.khata:
        return ['khata', 'ravi'];
      case EntryType.math:
        return ['math'];
      case EntryType.schedule:
        return ['schedule'];
      case EntryType.place:
        return ['place', 'vijayawada'];
      case EntryType.thing:
        return ['thing'];
      case EntryType.idea:
        return ['idea'];
      case EntryType.todo:
        return ['todo'];
      default:
        return [];
    }
  }
}