import 'package:meta/meta.dart';
import 'package:mobile_flutter_core/core/error/failure.dart';

/// Kết quả của một thao tác có thể thất bại: [Success] hoặc [Err].
///
/// Biến thể lỗi đặt tên là `Err` thay vì `Error` để không che mất
/// `dart:core.Error` (xem ADR-0006).
///
/// ```dart
/// final result = await repository.getProducts();
/// switch (result) {
///   case Success(:final value): render(value);
///   case Err(:final failure): showError(failure);
/// }
/// ```
@immutable
sealed class Result<T> {
  const new();

  const factory success(T value) = Success<T>;
  const factory error(Failure failure) = Err<T>;

  bool get isSuccess => this is Success<T>;
  bool get isError => this is Err<T>;

  T? get valueOrNull => switch (this) {
    Success(:final value) => value,
    Err() => null,
  };

  Failure? get failureOrNull => switch (this) {
    Success() => null,
    Err(:final failure) => failure,
  };

  R fold<R>({
    required R Function(T value) onSuccess,
    required R Function(Failure failure) onError,
  }) => switch (this) {
    Success(:final value) => onSuccess(value),
    Err(:final failure) => onError(failure),
  };

  Result<R> map<R>(R Function(T value) transform) => switch (this) {
    Success(:final value) => Success(transform(value)),
    Err(:final failure) => Err(failure),
  };

  Future<Result<R>> flatMap<R>(Future<Result<R>> Function(T value) next) =>
      switch (this) {
        Success(:final value) => next(value),
        Err(:final failure) => Future.value(Err(failure)),
      };
}

final class Success<T> extends Result<T> {
  const new(this.value);

  final T value;

  @override
  bool operator ==(Object other) => other is Success<T> && other.value == value;

  @override
  int get hashCode => Object.hash(Success, value);

  @override
  String toString() => 'Success($value)';
}

final class Err<T> extends Result<T> {
  const new(this.failure);

  final Failure failure;

  @override
  bool operator ==(Object other) => other is Err<T> && other.failure == failure;

  @override
  int get hashCode => Object.hash(Err, failure);

  @override
  String toString() => 'Err($failure)';
}
