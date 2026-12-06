// Runs tests for workspace packages.
//
// Usage:
//   dart run tool/test_runner.dart                       # every package with a test/ dir
//   dart run tool/test_runner.dart --coverage --package core_foundation
//
// Pure Dart packages run with `dart test`; packages depending on the Flutter
// SDK run with `flutter test`.
import 'dart:io';

import 'workspace.dart';

Future<void> main(List<String> args) async {
  final withCoverage = args.contains('--coverage');
  final packageIndex = args.indexOf('--package');
  String? onlyPackage;
  if (packageIndex != -1) {
    if (packageIndex + 1 >= args.length) {
      stderr.writeln('Missing package name. Usage: melos run test:module <package_name>');
      exit(64);
    }
    onlyPackage = args[packageIndex + 1];
  }

  var packages = readWorkspacePackages();
  if (onlyPackage != null) {
    packages = packages.where((p) => p.name == onlyPackage).toList();
    if (packages.isEmpty) {
      stderr.writeln('Unknown package "$onlyPackage". Known packages:');
      for (final p in readWorkspacePackages()) {
        stderr.writeln('  - ${p.name}');
      }
      exit(64);
    }
  }

  final failed = <String>[];
  var ran = 0;
  for (final package in packages) {
    if (!package.hasTests) {
      stdout.writeln('- ${package.name}: no test/ directory, skipped');
      continue;
    }
    final executable = package.usesFlutter ? 'flutter' : 'dart';
    final testArgs = [
      'test',
      // Dependencies are resolved once by `melos bootstrap`.
      if (package.usesFlutter) '--no-pub',
      if (withCoverage) package.usesFlutter ? '--coverage' : '--coverage=coverage',
    ];
    stdout.writeln('\n> ${package.name}: $executable ${testArgs.join(' ')}');
    final process = await Process.start(
      executable,
      testArgs,
      workingDirectory: package.directory,
      runInShell: true,
      mode: ProcessStartMode.inheritStdio,
    );
    ran++;
    if (await process.exitCode != 0) {
      failed.add(package.name);
    }
  }

  if (onlyPackage != null && ran == 0) {
    stderr.writeln('Package "$onlyPackage" has no test/ directory.');
    exit(1);
  }
  if (failed.isNotEmpty) {
    stderr.writeln('\nTests failed in: ${failed.join(', ')}');
    exit(1);
  }
  stdout.writeln('\nAll tests passed ($ran package(s)).');
}
