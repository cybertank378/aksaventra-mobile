import 'package:flutter_test/flutter_test.dart';

void main() {
  test('feature_exams workspace placeholder passes', () {
    // Arrange
    const packageName = 'feature_exams';

    // Act
    final isFeaturePackage = packageName.startsWith('feature_');

    // Assert
    expect(isFeaturePackage, isTrue);
  });
}
