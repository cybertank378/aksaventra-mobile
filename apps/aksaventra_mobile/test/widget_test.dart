import 'package:aksaventra_mobile/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('AksaventraApp renders the app shell', (tester) async {
    // Arrange
    const app = AksaventraApp();

    // Act
    await tester.pumpWidget(app);

    // Assert
    expect(find.byType(MaterialApp), findsOneWidget);
    expect(find.text('Aksaventra CBT'), findsOneWidget);
  });
}
