import 'package:flutter_test/flutter_test.dart';

void main() {
  test('feature_proctor workspace placeholder passes', () {
    // Arrange
    const packageName = 'feature_proctor';

    // Act
    final isFeaturePackage = packageName.startsWith('feature_');

    // Assert
    expect(isFeaturePackage, isTrue);
  });
}
