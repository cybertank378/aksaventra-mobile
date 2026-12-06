/// Discriminated union representing either a [Success] value of type [T]
/// or a [Failure] error of type [E].
sealed class Result<T, E> {
  const Result();

  bool get isSuccess => this is Success<T, E>;

  bool get isFailure => this is Failure<T, E>;

  T? get valueOrNull => switch (this) {
        Success<T, E>(:final value) => value,
        Failure<T, E>() => null,
      };

  E? get failureOrNull => switch (this) {
        Success<T, E>() => null,
        Failure<T, E>(:final failure) => failure,
      };

  R fold<R>({
    required R Function(T value) onSuccess,
    required R Function(E failure) onFailure,
  }) =>
      switch (this) {
        Success<T, E>(:final value) => onSuccess(value),
        Failure<T, E>(:final failure) => onFailure(failure),
      };

  Result<R, E> map<R>(R Function(T value) transform) => switch (this) {
        Success<T, E>(:final value) => Success<R, E>(transform(value)),
        Failure<T, E>(:final failure) => Failure<R, E>(failure),
      };

  Result<R, E> flatMap<R>(Result<R, E> Function(T value) transform) =>
      switch (this) {
        Success<T, E>(:final value) => transform(value),
        Failure<T, E>(:final failure) => Failure<R, E>(failure),
      };
}

/// Represents a successful computation holding [value].
final class Success<T, E> extends Result<T, E> {
  const Success(this.value);

  final T value;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Success<T, E> && other.value == value;

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() => 'Success($value)';
}

/// Represents a failed computation holding [failure].
final class Failure<T, E> extends Result<T, E> {
  const Failure(this.failure);

  final E failure;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Failure<T, E> && other.failure == failure;

  @override
  int get hashCode => failure.hashCode;

  @override
  String toString() => 'Failure($failure)';
}
