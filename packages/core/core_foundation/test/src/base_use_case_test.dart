import 'package:core_foundation/core_foundation.dart';
import 'package:test/test.dart';

final class _DoubleUseCase implements BaseUseCase<int, int> {
  @override
  Future<Result<int, AppFailure>> call(int params) async {
    if (params < 0) {
      return const Failure<int, AppFailure>(
        DomainFailure(message: 'Must be non-negative'),
      );
    }
    return Success<int, AppFailure>(params * 2);
  }
}

final class _PingUseCase implements BaseUseCase<String, NoParams> {
  @override
  Future<Result<String, AppFailure>> call(NoParams params) async {
    return const Success<String, AppFailure>('pong');
  }
}

void main() {
  group('BaseUseCase', () {
    test('returns Success when execution succeeds', () async {
      // Arrange
      final useCase = _DoubleUseCase();

      // Act
      final result = await useCase(21);

      // Assert
      expect(result, const Success<int, AppFailure>(42));
    });

    test('returns Failure when domain validation fails', () async {
      // Arrange
      final useCase = _DoubleUseCase();

      // Act
      final result = await useCase(-1);

      // Assert
      expect(result.isFailure, isTrue);
      expect(result.failureOrNull, isA<DomainFailure>());
    });

    test('supports NoParams with value equality', () async {
      // Arrange
      final useCase = _PingUseCase();
      const paramsA = NoParams();
      const paramsB = NoParams();

      // Act
      final result = await useCase(paramsA);

      // Assert
      expect(paramsA, equals(paramsB));
      expect(paramsA.hashCode, equals(paramsB.hashCode));
      expect(result, const Success<String, AppFailure>('pong'));
    });
  });
}
