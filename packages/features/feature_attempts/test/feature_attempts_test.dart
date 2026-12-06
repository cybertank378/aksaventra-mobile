import 'package:flutter_test/flutter_test.dart';

void main() {
  test('feature_attempts workspace placeholder passes', () {
    // Arrange
    const packageName = 'feature_attempts';

    // Act
    final isFeaturePackage = packageName.startsWith('feature_');

    // Assert
    expect(isFeaturePackage, isTrue);
  });
}
