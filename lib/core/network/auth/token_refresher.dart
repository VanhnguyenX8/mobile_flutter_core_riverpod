import 'package:dio/dio.dart';
import 'package:mobile_flutter_core/core/error/app_exception.dart';
import 'package:mobile_flutter_core/core/network/auth/auth_tokens.dart';

/// Gọi backend để đổi refresh token lấy cặp token mới.
abstract interface class TokenRefresher {
  /// Ném [UnauthorizedException] khi refresh token không còn hợp lệ.
  Future<AuthTokens> refresh(String refreshToken);
}

/// Refresh qua REST: `POST <path> { refreshToken }` trả về
/// `{ accessToken, refreshToken }`. Backend khác hợp đồng này thì đổi
/// [path] / tên field, hoặc tự implement [TokenRefresher].
///
/// `dio` phải là instance **không** gắn AuthInterceptor, để tránh vòng lặp
/// refresh.
class DioTokenRefresher implements TokenRefresher {
  new(
    this._dio, {
    this.path = '/auth/refresh',
    this.requestField = 'refreshToken',
    this.accessField = 'accessToken',
    this.refreshField = 'refreshToken',
  });

  final Dio _dio;
  final String path;
  final String requestField;
  final String accessField;
  final String refreshField;

  @override
  Future<AuthTokens> refresh(String refreshToken) async {
    try {
      final res = await _dio.post<Map<String, dynamic>>(
        path,
        data: {requestField: refreshToken},
      );
      final data = res.data;
      final access = data?[accessField];
      final refresh = data?[refreshField] ?? refreshToken;
      if (access is! String || refresh is! String) {
        throw const ServerException(message: 'Malformed refresh response');
      }
      return AuthTokens(accessToken: access, refreshToken: refresh);
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      if (status == 400 || status == 401 || status == 403) {
        throw UnauthorizedException('Refresh rejected ($status)');
      }
      rethrow;
    }
  }
}
