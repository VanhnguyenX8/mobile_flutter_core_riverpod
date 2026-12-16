import 'package:meta/meta.dart';

/// Lỗi ở mức nghiệp vụ mà repository trả về cho domain / presentation.
///
/// Dart thuần (không import Flutter/Dio) để domain layer dùng được.
/// Presentation chuyển [Failure] thành thông điệp đã localize
/// (xem `shared/extensions/failure_message.dart`).
@immutable
sealed class Failure implements Exception {
  const new({this.message, this.cause, this.stackTrace});

  /// Thông điệp kỹ thuật (để log), không hiển thị trực tiếp cho user.
  final String? message;
  final Object? cause;
  final StackTrace? stackTrace;

  @override
  String toString() {
    final name = switch (this) {
      NetworkFailure() => 'NetworkFailure',
      ServerFailure() => 'ServerFailure',
      UnauthorizedFailure() => 'UnauthorizedFailure',
      CacheFailure() => 'CacheFailure',
      CancelledFailure() => 'CancelledFailure',
      UnknownFailure() => 'UnknownFailure',
    };
    return '$name(${message ?? cause ?? ''})';
  }
}

/// Không có mạng, timeout, DNS lỗi...
final class NetworkFailure extends Failure {
  const new({super.message, super.cause, super.stackTrace});
}

/// Server trả lỗi (4xx khác 401, 5xx) hoặc response sai định dạng.
final class ServerFailure extends Failure {
  const new({
    this.statusCode,
    this.errorCode,
    super.message,
    super.cause,
    super.stackTrace,
  });

  final int? statusCode;

  /// Mã lỗi nghiệp vụ backend trả về (nếu có), ví dụ `EMAIL_TAKEN`.
  final String? errorCode;
}

/// Phiên đăng nhập hết hạn và refresh token thất bại.
final class UnauthorizedFailure extends Failure {
  const new({super.message, super.cause, super.stackTrace});
}

/// Lỗi đọc/ghi cache hoặc local database.
final class CacheFailure extends Failure {
  const new({super.message, super.cause, super.stackTrace});
}

/// User tự huỷ thao tác (đóng hộp thoại đăng nhập Google/Apple...). UI
/// thường bỏ qua, không hiện lỗi.
final class CancelledFailure extends Failure {
  const new({super.message, super.cause, super.stackTrace});
}

/// Mọi lỗi chưa được phân loại.
final class UnknownFailure extends Failure {
  const new({super.message, super.cause, super.stackTrace});
}
