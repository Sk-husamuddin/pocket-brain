// Tests for Pocket Brain theme and mock engine
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:pocket_brain/theme/neo_comic_theme.dart';
import 'package:pocket_brain/engine/mock_brain_engine.dart';
import 'package:pocket_brain/models/entry.dart';
import 'package:pocket_brain/models/trace.dart';
import 'package:pocket_brain/models/graph.dart';
import 'package:pocket_brain/models/responses.dart';

void main() {
  group('NeoComicTheme', () {
    test('creates theme with correct colors', () {
      final theme = NeoComicTheme();
      
      expect(theme.canvasCream, equals(const Color(0xFFFFFDF5)));
      expect(theme.inkBlack, equals(const Color(0xFF1E1B4B)));
      expect(theme.electricLime, equals(const Color(0xFF10E896)));
      expect(theme.electricViolet, equals(const Color(0xFFA855F7)));
      expect(theme.sunnyMarigold, equals(const Color(0xFFFBBF24)));
      expect(theme.bubblegumPink, equals(const Color(0xFFFF5C8D)));
      expect(theme.skyPop, equals(const Color(0xFF38BDF8)));
    });
    
    test('creates theme with correct radii', () {
      final theme = NeoComicTheme();
      
      expect(theme.borderRadiusSm, equals(BorderRadius.circular(4.0)));
      expect(theme.borderRadiusDefault, equals(BorderRadius.circular(8.0)));
      expect(theme.borderRadiusMd, equals(BorderRadius.circular(12.0)));
      expect(theme.borderRadiusLg, equals(BorderRadius.circular(16.0)));
      expect(theme.borderRadiusXl, equals(BorderRadius.circular(24.0)));
      expect(theme.borderRadiusFull, equals(BorderRadius.circular(9999.0)));
    });
    
    test('creates theme with correct spacing', () {
      expect(NeoComicTheme.spaceXs, equals(4.0));
      expect(NeoComicTheme.spaceSm, equals(8.0));
      expect(NeoComicTheme.spaceMd, equals(16.0));
      expect(NeoComicTheme.spaceLg, equals(24.0));
      expect(NeoComicTheme.spaceXl, equals(32.0));
      expect(NeoComicTheme.gutter, equals(16.0));
      expect(NeoComicTheme.margin, equals(20.0));
      expect(NeoComicTheme.captureDockOffset, equals(88.0));
    });
    
    test('creates hard shadows without blur', () {
      expect(NeoComicTheme.elevation0, isEmpty);
      
      final elevation1 = NeoComicTheme.elevation1.first;
      expect(elevation1.blurRadius, equals(0));
      expect(elevation1.spreadRadius, equals(0));
      expect(elevation1.offset, equals(const Offset(3, 3)));
      expect(elevation1.color, equals(const Color(0xFF1E1B4B)));
      
      final elevation2 = NeoComicTheme.elevation2.first;
      expect(elevation2.blurRadius, equals(0));
      expect(elevation2.offset, equals(const Offset(4, 4)));
      
      final elevation3 = NeoComicTheme.elevation3.first;
      expect(elevation3.blurRadius, equals(0));
      expect(elevation3.offset, equals(const Offset(6, 6)));
      
      expect(NeoComicTheme.elevationPressed, isEmpty);
    });
    
    test('category colors match design spec', () {
      final theme = NeoComicTheme();
      
      expect(theme.categoryColor('ideas'), equals(const Color(0xFF10E896)));
      expect(theme.categoryColor('tasks'), equals(const Color(0xFFA855F7)));
      expect(theme.categoryColor('people'), equals(const Color(0xFFFBBF24)));
      expect(theme.categoryColor('things'), equals(const Color(0xFFFF5C8D)));
      expect(theme.categoryColor('system'), equals(const Color(0xFF38BDF8)));
      expect(theme.categoryColor('unknown'), equals(const Color(0xFF1E1B4B)));
    });
  });
  
  group('MockBrainEngine', () {
    late MockBrainEngine engine;
    
    setUp(() {
      engine = MockBrainEngine();
    });
    
    test('initialize loads fixtures', () async {
      // Note: This will use fallback data since assets aren't in test bundle
      await engine.initialize();
      
      // Engine should be initialized (even with fallback data)
      final caps = await engine.capabilities();
      expect(caps.contract, equals('v0'));
      expect(caps.mode, equals('mock'));
      expect(caps.features.ocrOnDevice, isTrue);
      expect(caps.features.agentLoop, isTrue);
      expect(caps.features.mathInvariants, isTrue);
      expect(caps.features.khata, isTrue);
    });
    
    test('capabilities returns correct feature flags', () async {
      await engine.initialize();
      final caps = await engine.capabilities();
      
      expect(caps.contract, equals('v0'));
      expect(caps.features.ocrOnDevice, isTrue);
      expect(caps.features.agentLoop, isTrue);
      expect(caps.features.mathInvariants, isTrue);
      expect(caps.features.cloudAssist, isFalse);
      expect(caps.features.whereAmI, isTrue);
      expect(caps.features.khata, isTrue);
      expect(caps.features.vaultSync, isTrue);
      expect(caps.features.speechTranscribe, isTrue);
      expect(caps.features.pokedex, isFalse);
      expect(caps.features.stageImages, isTrue);
    });
    
    test('whereAmI returns Vijayawada location', () async {
      await engine.initialize();
      final location = await engine.whereAmI();
      
      expect(location['placeName'], equals('PVP Square Mall'));
      expect(location['address'], contains('Vijayawada'));
      expect(location['latitude'], closeTo(16.5062, 0.01));
      expect(location['longitude'], closeTo(80.6480, 0.01));
    });
    
    test('syncStatus returns mock status', () async {
      await engine.initialize();
      final status = await engine.syncStatus();
      
      expect(status.mode, equals('mock'));
      expect(status.outboxWaiting, equals(0));
      expect(status.cloudEnabled, isFalse);
    });
    
    test('syncNow returns success', () async {
      await engine.initialize();
      final result = await engine.syncNow();
      
      expect(result.ok, isTrue);
      expect(result.message, contains('mock'));
    });
    
    test('assist returns suggestions based on keywords', () async {
      await engine.initialize();
      
      // Test todo detection
      final todoResult = await engine.assist(line: 'Buy milk at 5pm');
      expect(todoResult.suggestion['type'], equals('todo'));
      expect(todoResult.confidence, greaterThan(0.8));
      
      // Test schedule detection
      final scheduleResult = await engine.assist(line: 'Team standup at 9am');
      expect(scheduleResult.suggestion['type'], equals('schedule'));
      
      // Test tablet detection
      final tabletResult = await engine.assist(line: 'Take azithromycin 500mg');
      expect(tabletResult.suggestion['type'], equals('tablet'));
      
      // Test khata detection
      final khataResult = await engine.assist(line: 'Lent Ravi 4200');
      expect(khataResult.suggestion['type'], equals('khata'));
      
      // Test math detection
      final mathResult = await engine.assist(line: '50 + 60 + 45');
      expect(mathResult.suggestion['type'], equals('math'));
      
      // Test place detection
      final placeResult = await engine.assist(line: 'PVP Mall address');
      expect(placeResult.suggestion['type'], equals('place'));
      
      // Test fallback to idea
      final ideaResult = await engine.assist(line: 'Random thought');
      expect(ideaResult.suggestion['type'], equals('idea'));
    });
    
    test('scan creates entry with delay', () async {
      await engine.initialize();
      final entry = await engine.scan(
        input: 'Buy groceries',
        source: EntrySource.text,
      );
      
      expect(entry.type, equals(EntryType.todo));
      expect(entry.status, equals(EntryStatus.saved));
      expect(entry.riskTier, equals(RiskTier.low));
    });
    
    test('confirm validates high risk entries', () async {
      await engine.initialize();
      
      // Create a high-risk entry (tablet)
      final tabletEntry = await engine.scan(
        input: 'azithromycin 500mg',
        source: EntrySource.photo,
      );
      
      expect(tabletEntry.riskTier, equals(RiskTier.high));
      expect(tabletEntry.status, equals(EntryStatus.needsConfirm));
      
      // Confirm without acknowledged_crop should fail
      expect(
        () => engine.confirm(tabletEntry.id, action: 'confirm', acknowledgedCrop: false),
        throwsException,
      );
      
      // Confirm with acknowledged_crop should succeed
      final confirmed = await engine.confirm(
        tabletEntry.id,
        action: 'confirm',
        acknowledgedCrop: true,
      );
      
      expect(confirmed.status, equals(EntryStatus.saved));
      expect(confirmed.revision, equals(2));
    });
    
    test('confirm validates sum mismatch', () async {
      await engine.initialize();
      
      // Create a math entry with sum mismatch
      final mathEntry = await engine.scan(
        input: '50 + 60 + 45 + 35 + 40',
        source: EntrySource.photo,
      );
      
      expect(mathEntry.hasSumMismatch, isTrue);
      expect(mathEntry.riskTier, equals(RiskTier.high));
      expect(mathEntry.status, equals(EntryStatus.needsConfirm));
      
      // Confirm without choose.sum should fail
      expect(
        () => engine.confirm(mathEntry.id, action: 'confirm', acknowledgedCrop: true),
        throwsException,
      );
      
      // Confirm with choose.sum=computed should succeed
      final confirmed = await engine.confirm(
        mathEntry.id,
        action: 'confirm',
        acknowledgedCrop: true,
        choose: {'sum': 'computed'},
      );
      
      expect(confirmed.status, equals(EntryStatus.saved));
    });
  });
  
  group('Entry model', () {
    test('fromJson and toJson are consistent', () {
      final json = {
        'id': 'test-id',
        'type': 'todo',
        'title': 'Test Entry',
        'body': 'Test body',
        'fields': {'key': 'value'},
        'tags': ['tag1', 'tag2'],
        'source': 'text',
        'status': 'saved',
        'risk_tier': 'low',
        'confidence': 0.95,
        'flags': [{'code': 'test_flag', 'data': 'test'}],
        'due_at': '2026-12-03T10:00:00Z',
        'done': false,
        'crop_ref': null,
        'created_at': '2026-12-02T18:00:00Z',
        'updated_at': '2026-12-02T18:00:00Z',
        'revision': 1,
        'links': [{'target_id': 'other-id', 'kind': 'related', 'weight': 0.5}],
      };
      
      final entry = Entry.fromJson(json);
      final encoded = entry.toJson();
      
      expect(encoded['id'], equals(json['id']));
      expect(encoded['type'], equals(json['type']));
      expect(encoded['title'], equals(json['title']));
      expect(encoded['body'], equals(json['body']));
      expect(encoded['tags'], equals(json['tags']));
      expect(encoded['source'], equals(json['source']));
      expect(encoded['status'], equals(json['status']));
      expect(encoded['risk_tier'], equals(json['risk_tier']));
      expect(encoded['confidence'], equals(json['confidence']));
      // DateTime.toIso8601String() includes milliseconds, so compare parsed dates
      expect(DateTime.parse(encoded['due_at'] as String), equals(DateTime.parse(json['due_at'] as String)));
      expect(encoded['done'], equals(json['done']));
      expect(encoded['revision'], equals(json['revision']));
    });
    
    test('categoryForType maps correctly', () {
      expect(Entry.categoryForType(EntryType.idea), equals('ideas'));
      expect(Entry.categoryForType(EntryType.todo), equals('tasks'));
      expect(Entry.categoryForType(EntryType.schedule), equals('tasks'));
      expect(Entry.categoryForType(EntryType.khata), equals('people'));
      expect(Entry.categoryForType(EntryType.tablet), equals('things'));
      expect(Entry.categoryForType(EntryType.math), equals('things'));
      expect(Entry.categoryForType(EntryType.place), equals('things'));
      expect(Entry.categoryForType(EntryType.thing), equals('things'));
      expect(Entry.categoryForType(EntryType.other), equals('system'));
      expect(Entry.categoryForType(EntryType.unsure), equals('system'));
    });
    
    test('hasSumMismatch detects sum_mismatch flag', () {
      final entryWithMismatch = Entry(
        id: 'test',
        type: EntryType.math,
        title: 'Math',
        body: 'Test',
        fields: {},
        tags: [],
        source: EntrySource.photo,
        status: EntryStatus.needsConfirm,
        riskTier: RiskTier.high,
        confidence: 0.9,
        flags: [EntryFlag(code: 'sum_mismatch', data: {'written': 230, 'computed': 225})],
        dueAt: null,
        done: false,
        cropRef: null,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        revision: 1,
        links: [],
      );
      
      final entryWithoutMismatch = Entry(
        id: 'test2',
        type: EntryType.math,
        title: 'Math',
        body: 'Test',
        fields: {},
        tags: [],
        source: EntrySource.photo,
        status: EntryStatus.saved,
        riskTier: RiskTier.low,
        confidence: 0.9,
        flags: [EntryFlag(code: 'other_flag')],
        dueAt: null,
        done: false,
        cropRef: null,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        revision: 1,
        links: [],
      );
      
      expect(entryWithMismatch.hasSumMismatch, isTrue);
      expect(entryWithoutMismatch.hasSumMismatch, isFalse);
    });
    
    test('isHighRisk detects high risk tier', () {
      final highRisk = Entry(
        id: 'test',
        type: EntryType.tablet,
        title: 'Tablet',
        body: 'Test',
        fields: {},
        tags: [],
        source: EntrySource.photo,
        status: EntryStatus.needsConfirm,
        riskTier: RiskTier.high,
        confidence: 0.9,
        flags: [],
        dueAt: null,
        done: false,
        cropRef: null,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        revision: 1,
        links: [],
      );
      
      final lowRisk = Entry(
        id: 'test2',
        type: EntryType.todo,
        title: 'Todo',
        body: 'Test',
        fields: {},
        tags: [],
        source: EntrySource.text,
        status: EntryStatus.saved,
        riskTier: RiskTier.low,
        confidence: 0.9,
        flags: [],
        dueAt: null,
        done: false,
        cropRef: null,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        revision: 1,
        links: [],
      );
      
      expect(highRisk.isHighRisk, isTrue);
      expect(lowRisk.isHighRisk, isFalse);
    });
  });
  
  group('Capabilities model', () {
    test('fromJson parses features correctly', () {
      final json = {
        'contract': 'v0',
        'mode': 'mock',
        'server_time': '2026-12-02T18:00:00Z',
        'features': {
          'ocr_on_device': true,
          'agent_loop': true,
          'math_invariants': true,
          'cloud_assist': false,
          'where_am_i': true,
          'khata': true,
          'vault_sync': true,
          'speech_transcribe': true,
          'pokedex': false,
          'stage_images': true,
        },
      };
      
      final caps = Capabilities.fromJson(json);
      
      expect(caps.contract, equals('v0'));
      expect(caps.mode, equals('mock'));
      expect(caps.features.ocrOnDevice, isTrue);
      expect(caps.features.agentLoop, isTrue);
      expect(caps.features.mathInvariants, isTrue);
      expect(caps.features.cloudAssist, isFalse);
      expect(caps.features.whereAmI, isTrue);
      expect(caps.features.khata, isTrue);
      expect(caps.features.vaultSync, isTrue);
      expect(caps.features.speechTranscribe, isTrue);
      expect(caps.features.pokedex, isFalse);
      expect(caps.features.stageImages, isTrue);
    });
  });
  
  group('Trace model', () {
    test('Trace.fromJson parses correctly', () {
      final json = {
        'run_id': 'test-run-id',
        'entry_id': 'test-entry-id',
        'started_at': '2026-12-02T18:00:00Z',
        'mode': 'on_device',
        'total_ms': 91,
        'steps': [
          {
            'stage': 'preprocess',
            'status': 'done',
            'ms': 18,
            'confidence': 0.99,
            'summary': 'Deskewed 14.2 degrees',
            'output': {},
            'image_ref': 'cleaned.jpg',
          },
        ],
        'decision': {
          'action': 'asked',
          'reason_codes': ['risk_tier_high'],
          'explanation': 'High risk entry',
        },
      };
      
      final trace = Trace.fromJson(json);
      
      expect(trace.runId, equals('test-run-id'));
      expect(trace.entryId, equals('test-entry-id'));
      expect(trace.mode, equals('on_device'));
      expect(trace.totalMs, equals(91));
      expect(trace.steps.length, equals(1));
      expect(trace.steps[0].stage, equals(TraceStage.preprocess));
      expect(trace.steps[0].status, equals(TraceStepStatus.done));
      expect(trace.decision.action, equals(DecisionAction.asked));
    });
  });
  
  group('Graph model', () {
    test('GraphResponse.fromJson parses correctly', () {
      final json = {
        'nodes': [
          {
            'id': 'node-1',
            'entry_id': 'entry-1',
            'label': 'Test Node',
            'type': 'todo',
            'group': 'tasks',
            'weight': 2,
            'stale': false,
            'created_at': '2026-12-02T18:00:00Z',
          },
        ],
        'edges': [
          {
            'source': 'node-1',
            'target': 'node-2',
            'kind': 'related',
            'weight': 0.7,
          },
        ],
        'total': 12,
        'capped': false,
      };
      
      final graph = GraphResponse.fromJson(json);
      
      expect(graph.nodes.length, equals(1));
      expect(graph.edges.length, equals(1));
      expect(graph.total, equals(12));
      expect(graph.capped, isFalse);
      expect(graph.nodes[0].group, equals(GraphGroup.tasks));
      expect(graph.edges[0].kind, equals(EdgeKind.related));
    });
  });
}