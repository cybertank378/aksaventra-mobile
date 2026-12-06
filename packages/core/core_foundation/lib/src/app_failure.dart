/// Base sealed hierarchy for all expected failures across the application.
///
/// Raw exceptions from infrastructure layers (Dio, Drift, platform channels)
/// must be mapped to one of these subtypes before crossing into presentation.
sealed class AppFailure {
  const AppFailure({
    required this.message,
    this.code,
  });

  final String message;
  final String? code;
}

/// Failure originating from network transport, HTTP status codes, or SSE streams.
final class NetworkFailure extends AppFailure {
  const NetworkFailure({
    required super.message,
    this.statusCode,
    super.code,
  });

  final int? statusCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is NetworkFailure &&
          other.message == message &&
          other.statusCode == statusCode &&
          other.code == code;

  @override
  int get hashCode => Object.hash(message, statusCode, code);

  @override
  String toString() =>
      'NetworkFailure(statusCode: $statusCode, code: $code, message: $message)';
}

/// Failure originating from business rules or domain invariants.
final class DomainFailure extends AppFailure {
  const DomainFailure({
    required super.message,
    super.code,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DomainFailure &&
          other.message == message &&
          other.code == code;

  @override
  int get hashCode => Object.hash(message, code);

  @override
  String toString() => 'DomainFailure(code: $code, message: $message)';
}

/// Failure originating from secure token storage or the encrypted Local Vault.
final class VaultFailure extends AppFailure {
  const VaultFailure({
    required super.message,
    super.code,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is VaultFailure &&
          other.message == message &&
          other.code == code;

  @override
  int get hashCode => Object.hash(message, code);

  @override
  String toString() => 'VaultFailure(code: $code, message: $message)';
}
