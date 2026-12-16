import 'package:mobile_flutter_core/core/error/result.dart';
import 'package:mobile_flutter_core/features/auth/domain/entities/user.dart';

/// Lý do phiên đăng nhập kết thúc.
enum SessionEndReason {
  /// Refresh token bị từ chối (đăng xuất ngoài ý muốn).
  expired,

  /// User chủ động đăng xuất.
  loggedOut,
}

enum SocialProvider { google, apple }

/// Đăng nhập bằng tài khoản mạng xã hội. Chỉ backend hỗ trợ (Firebase Auth)
/// mới implement interface này.
abstract interface class SocialSignIn {
  /// Provider dùng được trên platform hiện tại (Apple chỉ có trên iOS/macOS).
  Set<SocialProvider> get availableProviders;

  /// `CancelledFailure` khi user đóng hộp thoại đăng nhập.
  Future<Result<User>> signInWith(SocialProvider provider);
}

abstract interface class AuthRepository {
  /// Khôi phục phiên lúc mở app. `null` khi chưa đăng nhập.
  ///
  /// Mất mạng thì dùng thông tin user đã lưu, để app vẫn mở được offline.
  Future<Result<User?>> restoreSession();

  Future<Result<User>> login({
    required String username,
    required String password,
  });

  /// Tạo tài khoản. Không tự đăng nhập: user đăng nhập lại sau khi tạo.
  Future<Result<void>> register(RegisterParams params);

  /// Đăng xuất và xoá toàn bộ dữ liệu của user trên máy.
  Future<void> logout();

  /// Phát khi phiên kết thúc (hết hạn hoặc đăng xuất).
  Stream<SessionEndReason> get sessionEnded;
}
