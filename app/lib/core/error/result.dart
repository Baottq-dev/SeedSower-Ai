import 'package:seedsower_ai/core/error/failures.dart';

/// Functional Result type for error handling without exceptions.
///
/// Usage:
/// ```dart
/// final result = await someOperation();
/// switch (result) {
///   case Success(:final value): handleSuccess(value);
///   case Err(:final failure): handleError(failure);
/// }
/// ```
sealed class Result<T> {
  const Result();

  bool get isSuccess => this is Success<T>;
  bool get isError => this is Err<T>;

  /// Returns the value if Success, otherwise [fallback].
  T getOrElse(T fallback) => switch (this) {
        Success(:final value) => value,
        Err() => fallback,
      };

  /// Transforms the value if Success, passes through Err.
  Result<U> map<U>(U Function(T value) transform) => switch (this) {
        Success(:final value) => Success(transform(value)),
        Err(:final failure) => Err(failure),
      };

  /// Chains another Result-returning operation.
  Result<U> flatMap<U>(Result<U> Function(T value) transform) =>
      switch (this) {
        Success(:final value) => transform(value),
        Err(:final failure) => Err(failure),
      };
}

final class Success<T> extends Result<T> {
  const Success(this.value);

  final T value;

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is Success<T> && other.value == value;

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() => 'Success($value)';
}

final class Err<T> extends Result<T> {
  const Err(this.failure);

  final Failure failure;

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is Err<T> && other.failure == failure;

  @override
  int get hashCode => failure.hashCode;

  @override
  String toString() => 'Err($failure)';
}
