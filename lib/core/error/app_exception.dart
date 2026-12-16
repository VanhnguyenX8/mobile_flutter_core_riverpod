/// Exception mà data source (remote/local) ném ra. Repository bắt chúng và
/// chuyển thành `Failure` qua `mapExceptionToFailure`.
///
/// Phase 3: `ErrorInterceptor` chuyển `DioException` thành các class này,
/// nên tầng mapping ở đây vẫn là Dart thuần.
sealed class AppException implements Exception {
  const new([this.message]);

  final String? message;

  @override
  String toString() {
    final name = switch (this) {
      NetworkException() => 'NetworkException',
      ServerException() => 'ServerException',
      UnauthorizedException() => 'UnauthorizedException',
      CacheException() => 'CacheException',
    };
    return '$name(${message ?? ''})';
  }
}

final class NetworkException extends AppException {
  const new([super.message]);
}

final class ServerException extends AppException {
  const new({this.statusCode, this.errorCode, String? message})
    : super(message);

  final int? statusCode;
  final String? errorCode;
}

final class UnauthorizedException extends AppException {
  const new([super.message]);
}

final class CacheException extends AppException {
  const new([super.message]);
}
