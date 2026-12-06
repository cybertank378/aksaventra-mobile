import 'package:core_foundation/src/app_failure.dart';
import 'package:core_foundation/src/result.dart';

/// Contract for asynchronous application use cases.
///
/// Every use case returns a [Result] with [AppFailure] and must not throw
/// raw exceptions to the presentation layer.
abstract interface class BaseUseCase<T, Params> {
  Future<Result<T, AppFailure>> call(Params params);
}

/// Marker parameter for use cases that require no input arguments.
final class NoParams {
  const NoParams();

  @override
  bool operator ==(Object other) => identical(this, other) || other is NoParams;

  @override
  int get hashCode => 0;
}
