import 'package:flutter_test/flutter_test.dart';

void main() {
  test('feature_auth workspace placeholder passes', () {
    // Arrange
    const packageName = 'feature_auth';

    // Act
    final isFeaturePackage = packageName.startsWith('feature_');

    // Assert
    expect(isFeaturePackage, isTrue);
  });
}
