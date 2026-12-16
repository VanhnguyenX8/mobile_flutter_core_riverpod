import 'package:dio/dio.dart';
import 'package:mobile_flutter_core/core/error/app_exception.dart';

/// Chuyển [DioException] thành [AppException] (đặt vào `DioException.error`)
/// để tầng trên chỉ cần làm việc với lỗi của app.
///
/// Body lỗi của backend được đọc theo dạng
/// `{ "code": "...", "message": "..." }` (hoặc `error` thay cho `code`).
/// Backend trả dạng khác thì sửa [_parseBody].
class ErrorInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (err.error is AppException) {
      handler.next(err);
      return;
    }
    handler.next(err.copyWith(error: mapDioException(err)));
  }

  static AppException mapDioException(DioException err) {
    switch (err.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return NetworkException('Timeout: ${err.type.name}');
      case DioExceptionType.connectionError:
        return NetworkException(err.message ?? 'Connection error');
      case DioExceptionType.badCertificate:
        return const NetworkException('Bad certificate (pinning failed)');
      case DioExceptionType.cancel:
        return const NetworkException('Request cancelled');
      case DioExceptionType.badResponse:
        final status = err.response?.statusCode;
        final (code, message) = _parseBody(err.response?.data);
        if (status == 401) return UnauthorizedException(message);
        return ServerException(
          statusCode: status,
          errorCode: code,
          message: message ?? err.message,
        );
      case DioExceptionType.unknown:
        return NetworkException(err.message ?? err.error?.toString());
    }
  }

  static (String?, String?) _parseBody(Object? data) {
    if (data is Map) {
      final code = data['code'] ?? data['error'];
      final message = data['message'];
      return (code?.toString(), message?.toString());
    }
    return (null, null);
  }
}
