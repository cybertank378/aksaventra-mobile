// Enforces the architecture boundaries from .agent/rules/aksaventra-cbt-rules.md:
//   1. A feature_* package never depends on or imports another feature_*.
//   2. core_* packages never depend on or import feature_*.
//   3. domain/ and application/ layers of features stay Pure Dart.
//   4. core_foundation stays Pure Dart.
import 'dart:io';

import 'workspace.dart';

final _importPattern = RegExp(r'''^\s*(?:import|export)\s+['"]([^'"]+)['"]''', multiLine: true);
final _featureImport = RegExp(r'^package:(feature_\w+)/');
final _featureDependency = RegExp(r'^\s+(feature_\w+)\s*:', multiLine: true);

const _impureImports = [
  'package:flutter/',
  'package:flutter_test/',
  'package:dio/',
  'package:drift/',
  'package:flutter_secure_storage/',
  'dart:ui',
  'dart:io',
];

void main() {
  final violations = <String>[];

  for (final package in readWorkspacePackages()) {
    final isCore = package.name.startsWith('core_');
    if (!package.isFeature && !isCore) continue;

    for (final match in _featureDependency.allMatches(package.pubspec)) {
      final dependency = match.group(1)!;
      if (dependency != package.name) {
        violations.add('${package.directory}/pubspec.yaml: depends on $dependency');
      }
    }

    for (final file in _dartFiles(package.directory)) {
      final path = file.path.replaceAll(r'\', '/');
      final source = file.readAsStringSync();
      final inPureLayer = package.isFeature &&
          (path.contains('/lib/src/domain/') || path.contains('/lib/src/application/'));
      final inFoundation = package.name == 'core_foundation' && path.contains('/lib/');

      for (final match in _importPattern.allMatches(source)) {
        final uri = match.group(1)!;
        final featureMatch = _featureImport.firstMatch(uri);
        if (featureMatch != null && featureMatch.group(1) != package.name) {
          violations.add('$path: imports $uri (cross-feature / core->feature)');
        }
        if ((inPureLayer || inFoundation) && _impureImports.any(uri.startsWith)) {
          violations.add('$path: imports $uri (layer must be Pure Dart)');
        }
      }
    }
  }

  if (violations.isEmpty) {
    stdout.writeln('Architecture boundaries OK.');
    return;
  }
  stderr.writeln('Architecture boundary violations (${violations.length}):');
  for (final v in violations) {
    stderr.writeln('  - $v');
  }
  exit(1);
}

Iterable<File> _dartFiles(String packageDirectory) sync* {
  for (final sub in ['lib', 'test']) {
    final dir = Directory('$packageDirectory/$sub');
    if (!dir.existsSync()) continue;
    yield* dir
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'));
  }
}
