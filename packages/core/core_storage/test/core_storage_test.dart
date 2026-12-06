import 'package:flutter_test/flutter_test.dart';

void main() {
  test('core_storage workspace placeholder passes', () {
    // Arrange
    const packageName = 'core_storage';

    // Act
    final isCorePackage = packageName.startsWith('core_');

    // Assert
    expect(isCorePackage, isTrue);
  });
}
