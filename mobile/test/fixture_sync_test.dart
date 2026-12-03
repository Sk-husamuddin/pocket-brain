// Test that verifies fixtures in assets/fixtures match contract/fixtures
import 'dart:io';
import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:crypto/crypto.dart';

void main() {
  group('Fixture Sync', () {
    // When running from mobile/ directory, contract is ../contract
    final contractDir = Directory('../contract/fixtures');
    final assetsDir = Directory('assets/fixtures');

    test('contract/fixtures directory exists', () {
      expect(contractDir.existsSync(), isTrue, reason: 'contract/fixtures directory should exist');
    });

    test('mobile/assets/fixtures directory exists', () {
      expect(assetsDir.existsSync(), isTrue, reason: 'mobile/assets/fixtures directory should exist');
    });

    test('all JSON files in contract/fixtures exist in mobile/assets/fixtures', () {
      final contractFiles = contractDir
          .listSync()
          .where((f) => f is File && f.path.endsWith('.json'))
          .map((f) => (f as File).uri.pathSegments.last)
          .toSet();

      final assetsFiles = assetsDir
          .listSync()
          .where((f) => f is File && f.path.endsWith('.json'))
          .map((f) => (f as File).uri.pathSegments.last)
          .toSet();

      final missing = contractFiles.difference(assetsFiles);
      expect(missing, isEmpty, reason: 'Missing fixture files in assets/fixtures: $missing');
    });

    test('no extra JSON files in mobile/assets/fixtures', () {
      final contractFiles = contractDir
          .listSync()
          .where((f) => f is File && f.path.endsWith('.json'))
          .map((f) => (f as File).uri.pathSegments.last)
          .toSet();

      final assetsFiles = assetsDir
          .listSync()
          .where((f) => f is File && f.path.endsWith('.json'))
          .map((f) => (f as File).uri.pathSegments.last)
          .toSet();

      final extra = assetsFiles.difference(contractFiles);
      expect(extra, isEmpty, reason: 'Extra fixture files in assets/fixtures not in contract: $extra');
    });

    test('all fixture files have identical content (SHA256)', () {
      final contractFiles = contractDir
          .listSync()
          .where((f) => f is File && f.path.endsWith('.json'))
          .cast<File>();

      for (final contractFile in contractFiles) {
        final fileName = contractFile.uri.pathSegments.last;
        final assetsFile = File('${assetsDir.path}/$fileName');

        expect(assetsFile.existsSync(), isTrue, reason: '$fileName missing in assets');

        final contractBytes = contractFile.readAsBytesSync();
        final assetsBytes = assetsFile.readAsBytesSync();

        final contractHash = sha256.convert(contractBytes).toString();
        final assetsHash = sha256.convert(assetsBytes).toString();

        expect(
          assetsHash,
          equals(contractHash),
          reason: '$fileName content differs between contract/fixtures and assets/fixtures',
        );
      }
    });

    test('all fixture files are valid JSON', () {
      final assetsFiles = assetsDir
          .listSync()
          .where((f) => f is File && f.path.endsWith('.json'))
          .cast<File>();

      for (final assetsFile in assetsFiles) {
        final content = assetsFile.readAsStringSync();
        expect(
          () => json.decode(content),
          returnsNormally,
          reason: '${assetsFile.uri.pathSegments.last} is not valid JSON',
        );
      }
    });

    test('required fixture files exist', () {
      const requiredFiles = [
        'entries.json',
        'graph.json',
        'runs.json',
        'traces.json',
        'capabilities.json',
        'sync_status.json',
        'claims.json',
        'metrics.json',
      ];

      for (final fileName in requiredFiles) {
        final assetsFile = File('${assetsDir.path}/$fileName');
        expect(assetsFile.existsSync(), isTrue, reason: 'Required fixture $fileName missing');
      }
    });

    test('entries.json has 12 entries', () {
      final file = File('${assetsDir.path}/entries.json');
      final content = file.readAsStringSync();
      final entries = json.decode(content) as List;
      expect(entries.length, equals(12), reason: 'entries.json should have 12 entries');
    });

    test('graph.json has correct structure', () {
      final file = File('${assetsDir.path}/graph.json');
      final content = file.readAsStringSync();
      final graph = json.decode(content) as Map<String, dynamic>;
      
      expect(graph.containsKey('nodes'), isTrue);
      expect(graph.containsKey('edges'), isTrue);
      expect(graph.containsKey('total'), isTrue);
      expect(graph.containsKey('capped'), isTrue);
    });

    test('runs.json has 4 runs', () {
      final file = File('${assetsDir.path}/runs.json');
      final content = file.readAsStringSync();
      final runs = json.decode(content) as List;
      expect(runs.length, equals(4), reason: 'runs.json should have 4 runs');
    });

    test('traces.json has 4 traces', () {
      final file = File('${assetsDir.path}/traces.json');
      final content = file.readAsStringSync();
      final traces = json.decode(content) as Map<String, dynamic>;
      expect(traces.length, equals(4), reason: 'traces.json should have 4 traces');
    });

    test('claims.json all have status not_run', () {
      final file = File('${assetsDir.path}/claims.json');
      final content = file.readAsStringSync();
      final claims = json.decode(content) as Map<String, dynamic>;
      final items = claims['items'] as List;
      
      for (final claim in items) {
        expect(claim['status'], equals('not_run'), 
          reason: 'Claim ${claim['id']} should have status not_run');
      }
    });

    test('metrics.json has measured false', () {
      final file = File('${assetsDir.path}/metrics.json');
      final content = file.readAsStringSync();
      final metrics = json.decode(content) as Map<String, dynamic>;
      
      expect(metrics['measured'], equals(false), reason: 'metrics should have measured: false');
      expect(metrics['n_traces'], equals(0), reason: 'metrics should have n_traces: 0');
    });
  });
}