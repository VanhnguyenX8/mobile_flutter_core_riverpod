import 'dart:async';

import 'package:dio/dio.dart';
import 'package:dio_smart_retry/dio_smart_retry.dart';

/// Extra key để tắt retry cho một request.
const disableRetryExtraKey = 'retry.disable';

const _idempotentMethods = {'GET', 'HEAD', 'OPTIONS', 'PUT', 'DELETE'};
const _retryableStatuses = {408, 429, 502, 503, 504};

/// Retry với backoff (1s, 3s, 5s), chỉ cho:
/// - method idempotent (không retry POST/PATCH để tránh tạo trùng dữ liệu),
/// - lỗi kết nối/timeout hoặc status tạm thời (408, 429, 502, 503, 504).
RetryInterceptor buildRetryInterceptor(
  Dio dio, {
  void Function(String message)? log,
}) {
  return RetryInterceptor(dio: dio, logPrint: log, retryEvaluator: shouldRetry);
}

FutureOr<bool> shouldRetry(DioException error, int attempt) {
  final request = error.requestOptions;
  if (request.extra[disableRetryExtraKey] == true) return false;
  if (!_idempotentMethods.contains(request.method.toUpperCase())) return false;

  return switch (error.type) {
    DioExceptionType.connectionTimeout ||
    DioExceptionType.sendTimeout ||
    DioExceptionType.receiveTimeout ||
    DioExceptionType.connectionError => true,
    DioExceptionType.badResponse => _retryableStatuses.contains(
      error.response?.statusCode,
    ),
    DioExceptionType.cancel ||
    DioExceptionType.badCertificate ||
    DioExceptionType.transformTimeout ||
    DioExceptionType.unknown => false,
  };
}
