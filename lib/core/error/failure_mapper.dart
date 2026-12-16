import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:mobile_flutter_core/core/error/app_exception.dart';
import 'package:mobile_flutter_core/core/error/failure.dart';
import 'package:mobile_flutter_core/core/error/result.dart';

/// Chuyển mọi lỗi bắt được thành [Failure].
///
/// File này dành cho data layer (được phép biết Dio). Domain chỉ import
/// `result.dart` và `failure.dart`.
Failure mapExceptionToFailure(Object error, StackTrace stackTrace) {
  return switch (error) {
    Failure() => error,
    // ErrorInterceptor đã gói AppException vào DioException.error.
    DioException(error: final AppException inner) => mapExceptionToFailure(
      inner,
      stackTrace,
    ),
    DioException(:final error?) when error is! DioException =>
      mapExceptionToFailure(error, stackTrace),
    DioException() => NetworkFailure(
      message: error.message,
      cause: error,
      stackTrace: stackTrace,
    ),
    NetworkException(:final message) => NetworkFailure(
      message: message,
      cause: error,
      stackTrace: stackTrace,
    ),
    ServerException(:final statusCode, :final errorCode, :final message) =>
      ServerFailure(
        statusCode: statusCode,
        errorCode: errorCode,
        message: message,
        cause: error,
        stackTrace: stackTrace,
      ),
    UnauthorizedException(:final message) => UnauthorizedFailure(
      message: message,
      cause: error,
      stackTrace: stackTrace,
    ),
    CacheException(:final message) => CacheFailure(
      message: message,
      cause: error,
      stackTrace: stackTrace,
    ),
    SocketException() || TimeoutException() => NetworkFailure(
      message: error.toString(),
      cause: error,
      stackTrace: stackTrace,
    ),
    FormatException(:final message) => ServerFailure(
      message: 'Invalid response format: $message',
      cause: error,
      stackTrace: stackTrace,
    ),
    _ => UnknownFailure(
      message: error.toString(),
      cause: error,
      stackTrace: stackTrace,
    ),
  };
}

/// Chạy [body], gói kết quả thành [Result]. Dùng trong repository:
///
/// ```dart
/// Future<Result<User>> getMe() => guard(() => _remote.getMe());
/// ```
Future<Result<T>> guard<T>(Future<T> Function() body) async {
  try {
    return Success(await body());
  } on Object catch (error, stackTrace) {
    return Err(mapExceptionToFailure(error, stackTrace));
  }
}

/// Bản đồng bộ của [guard].
Result<T> guardSync<T>(T Function() body) {
  try {
    return Success(body());
  } on Object catch (error, stackTrace) {
    return Err(mapExceptionToFailure(error, stackTrace));
  }
}
