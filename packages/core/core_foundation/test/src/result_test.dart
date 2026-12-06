import 'package:core_foundation/core_foundation.dart';
import 'package:test/test.dart';

void main() {
  group('Result', () {
    test('Success exposes value and invokes onSuccess in fold', () {
      // Arrange
      const Result<int, AppFailure> result = Success<int, AppFailure>(42);

      // Act
      final folded = result.fold(
        onSuccess: (value) => 'ok:$value',
        onFailure: (failure) => 'err:${failure.message}',
      );

      // Assert
      expect(result.isSuccess, isTrue);
      expect(result.isFailure, isFalse);
      expect(result.valueOrNull, 42);
      expect(result.failureOrNull, isNull);
      expect(folded, 'ok:42');
    });

    test('Failure exposes failure and invokes onFailure in fold', () {
      // Arrange
      const failure = DomainFailure(message: 'Invalid token', code: 'TOKEN_INVALID');
      const Result<int, AppFailure> result = Failure<int, AppFailure>(failure);

      // Act
      final folded = result.fold(
        onSuccess: (value) => 'ok:$value',
        onFailure: (err) => 'err:${err.code}:${err.message}',
      );

      // Assert
      expect(result.isSuccess, isFalse);
      expect(result.isFailure, isTrue);
      expect(result.valueOrNull, isNull);
      expect(result.failureOrNull, failure);
      expect(folded, 'err:TOKEN_INVALID:Invalid token');
    });

    test('map transforms Success value and preserves Failure', () {
      // Arrange
      const Result<int, AppFailure> ok = Success<int, AppFailure>(10);
      const failure = VaultFailure(message: 'Cipher error');
      const Result<int, AppFailure> err = Failure<int, AppFailure>(failure);

      // Act
      final mappedOk = ok.map((value) => value * 2);
      final mappedErr = err.map((value) => value * 2);

      // Assert
      expect(mappedOk, const Success<int, AppFailure>(20));
      expect(mappedErr, const Failure<int, AppFailure>(failure));
    });

    test('flatMap chains Success and short-circuits Failure', () {
      // Arrange
      const Result<int, AppFailure> ok = Success<int, AppFailure>(5);
      const failure = DomainFailure(message: 'Stopped');
      const Result<int, AppFailure> err = Failure<int, AppFailure>(failure);
      var calledForErr = false;

      // Act
      final chainedOk = ok.flatMap(
        (value) => Success<String, AppFailure>('v=$value'),
      );
      final chainedErr = err.flatMap((value) {
        calledForErr = true;
        return Success<String, AppFailure>('v=$value');
      });

      // Assert
      expect(chainedOk, const Success<String, AppFailure>('v=5'));
      expect(chainedErr, const Failure<String, AppFailure>(failure));
      expect(calledForErr, isFalse);
    });

    test('equality, hashCode, and toString work for Success and Failure', () {
      // Arrange
      const a = Success<int, AppFailure>(1);
      const b = Success<int, AppFailure>(1);
      const c = Success<int, AppFailure>(2);
      const f1 = Failure<int, AppFailure>(DomainFailure(message: 'x'));
      const f2 = Failure<int, AppFailure>(DomainFailure(message: 'x'));

      // Act & Assert
      expect(a, equals(b));
      expect(a.hashCode, equals(b.hashCode));
      expect(a, isNot(equals(c)));
      expect(f1, equals(f2));
      expect(f1.hashCode, equals(f2.hashCode));
      expect(a.toString(), contains('Success'));
      expect(f1.toString(), contains('Failure'));
    });
  });
}
