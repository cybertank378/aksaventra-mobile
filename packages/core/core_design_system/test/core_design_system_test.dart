import 'package:flutter_test/flutter_test.dart';

void main() {
  test('core_design_system workspace placeholder passes', () {
    // Arrange
    const packageName = 'core_design_system';

    // Act
    final isCorePackage = packageName.startsWith('core_');

    // Assert
    expect(isCorePackage, isTrue);
  });
}
