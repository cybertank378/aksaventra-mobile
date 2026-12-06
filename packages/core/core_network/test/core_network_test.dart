import 'package:test/test.dart';

void main() {
  test('core_network workspace placeholder passes', () {
    // Arrange
    const packageName = 'core_network';

    // Act
    final isCorePackage = packageName.startsWith('core_');

    // Assert
    expect(isCorePackage, isTrue);
  });
}
