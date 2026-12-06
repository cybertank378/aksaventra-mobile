import 'dart:io';

/// A package listed under `workspace:` in the root `pubspec.yaml`.
class WorkspacePackage {
  WorkspacePackage({
    required this.name,
    required this.directory,
    required this.pubspec,
  });

  final String name;
  final String directory;
  final String pubspec;

  bool get usesFlutter => RegExp(r'sdk:\s*flutter').hasMatch(pubspec);

  bool get hasTests => Directory('$directory/test').existsSync();

  bool get isFeature => name.startsWith('feature_');
}

/// Reads the workspace member list from the root `pubspec.yaml`.
///
/// Must be run from the workspace root (Melos does this for `run` scripts).
List<WorkspacePackage> readWorkspacePackages() {
  final lines = File('pubspec.yaml').readAsLinesSync();
  final packages = <WorkspacePackage>[];
  var inWorkspace = false;
  for (final line in lines) {
    if (line.trimRight() == 'workspace:') {
      inWorkspace = true;
      continue;
    }
    if (!inWorkspace) continue;
    final match = RegExp(r'^\s+-\s+(\S+)\s*$').firstMatch(line);
    if (match == null) {
      if (line.trim().isEmpty) continue;
      break;
    }
    final directory = match.group(1)!;
    final pubspec = File('$directory/pubspec.yaml').readAsStringSync();
    final name = RegExp(r'^name:\s*(\S+)', multiLine: true).firstMatch(pubspec)!.group(1)!;
    packages.add(WorkspacePackage(name: name, directory: directory, pubspec: pubspec));
  }
  return packages;
}
