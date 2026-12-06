import 'package:flutter/material.dart';

void main() {
  runApp(const AksaventraApp());
}

/// Composition root of Aksaventra CBT.
///
/// Dependency injection (`get_it`) and routing (`go_router`) are wired here
/// once the feature packages are implemented (ISSUE-19+).
class AksaventraApp extends StatelessWidget {
  const AksaventraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: 'Aksaventra CBT',
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: Center(child: Text('Aksaventra CBT')),
      ),
    );
  }
}
