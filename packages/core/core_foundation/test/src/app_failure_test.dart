import 'package:core_foundation/core_foundation.dart';
import 'package:test/test.dart';

void main() {
  group('AppFailure', () {
    test('NetworkFailure stores message, statusCode, and code with value equality', () {
      // Arrange
      const AppFailure a = NetworkFailure(
        message: 'Unauthorized',
        statusCode: 401,
        code: 'AUTH_401',
      );
      const AppFailure b = NetworkFailure(
        message: 'Unauthorized',
        statusCode: 401,
        code: 'AUTH_401',
      );
      const AppFailure c = NetworkFailure(message: 'Timeout', code: 'TIMEOUT');

      // Act
      final label = switch (a) {
        NetworkFailure(:final statusCode) => 'net:$statusCode',
        DomainFailure() => 'domain',
        VaultFailure() => 'vault',
      };

      // Assert
      expect(a, equals(b));
      expect(a.hashCode, equals(b.hashCode));
      expect(a, isNot(equals(c)));
      expect(label, 'net:401');
      expect(a.toString(), contains('NetworkFailure'));
    });

    test('DomainFailure supports exhaustive pattern matching and equality', () {
      // Arrange
      const AppFailure a = DomainFailure(
        message: 'Device conflict',
        code: 'SINGLE_DEVICE_CONFLICT',
      );
      const AppFailure b = DomainFailure(
        message: 'Device conflict',
        code: 'SINGLE_DEVICE_CONFLICT',
      );

      // Act
      final label = switch (a) {
        NetworkFailure() => 'net',
        DomainFailure(:final code) => 'domain:$code',
        VaultFailure() => 'vault',
      };

      // Assert
      expect(a, equals(b));
      expect(a.hashCode, equals(b.hashCode));
      expect(label, 'domain:SINGLE_DEVICE_CONFLICT');
      expect(a.toString(), contains('DomainFailure'));
    });

    test('VaultFailure supports exhaustive pattern matching and equality', () {
      // Arrange
      const AppFailure a = VaultFailure(
        message: 'Failed to open encrypted vault',
        code: 'VAULT_OPEN_ERROR',
      );
      const AppFailure b = VaultFailure(
        message: 'Failed to open encrypted vault',
        code: 'VAULT_OPEN_ERROR',
      );

      // Act
      final label = switch (a) {
        NetworkFailure() => 'net',
        DomainFailure() => 'domain',
        VaultFailure(:final code) => 'vault:$code',
      };

      // Assert
      expect(a, equals(b));
      expect(a.hashCode, equals(b.hashCode));
      expect(label, 'vault:VAULT_OPEN_ERROR');
      expect(a.toString(), contains('VaultFailure'));
    });
  });
}
