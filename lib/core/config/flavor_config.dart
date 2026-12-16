import 'package:mobile_flutter_core/core/config/env/app_env.dart';
import 'package:mobile_flutter_core/core/config/flavor.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'flavor_config.g.dart';

/// Cấu hình bất biến theo flavor, được tạo trong `main_<flavor>.dart`
/// và inject vào toàn app qua [flavorConfigProvider].
final class FlavorConfig {
  const new({
    required this.flavor,
    required this.appName,
    required this.env,
    required this.enableNetworkLogs,
    required this.enableCertificatePinning,
    this.certificatePins = const {},
    this.authBackend = AuthBackend.rest,
  }) : assert(
         !enableCertificatePinning || certificatePins.length > 0,
         'Bật certificate pinning thì phải khai báo certificatePins.',
       );

  final Flavor flavor;
  final String appName;
  final AppEnv env;

  /// Bật TalkerDioLogger (chỉ nên bật ở dev).
  final bool enableNetworkLogs;

  /// Bật certificate pinning cho ApiClient (thường bật ở staging/prod).
  final bool enableCertificatePinning;

  /// SHA-256 (base64) của leaf certificate được chấp nhận. Pin là thông tin
  /// công khai nên không cần để trong .env. Xem `certificate_pinning.dart`.
  final Set<String> certificatePins;

  /// Backend đăng nhập. `firebase` chỉ có hiệu lực khi Firebase đã được cấu
  /// hình cho flavor (xem docs/firebase.md); nếu chưa, app dùng `rest`.
  final AuthBackend authBackend;
}

/// Nơi xác thực user.
enum AuthBackend {
  /// REST API (`/auth/login`, `/auth/refresh`), token tự quản lý.
  rest,

  /// Firebase Authentication (email/password, Google, Apple). Access token gửi
  /// lên API là Firebase ID token.
  firebase,
}

/// Phải được override trong `bootstrap()`. Đọc provider này khi chưa override
/// là lỗi lập trình, nên ném [StateError] để lộ ra ngay lúc dev.
@Riverpod(keepAlive: true)
FlavorConfig flavorConfig(Ref ref) => throw StateError(
  'flavorConfigProvider chưa được override. '
  'Hãy chạy app qua main_<flavor>.dart.',
);
