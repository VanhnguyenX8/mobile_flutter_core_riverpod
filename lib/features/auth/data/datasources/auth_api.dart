import 'package:dio/dio.dart';
import 'package:mobile_flutter_core/core/network/auth/auth_interceptor.dart';
import 'package:mobile_flutter_core/features/auth/data/dtos/auth_dtos.dart';
import 'package:retrofit/retrofit.dart';

part 'auth_api.g.dart';

/// Endpoint auth. Login/register không gắn access token
/// (`skipAuthExtraKey`), để 401 do sai mật khẩu không kích hoạt refresh.
///
/// Refresh token do `DioTokenRefresher` (core/network) gọi, không nằm ở đây.
@RestApi()
abstract class AuthApi {
  factory(Dio dio) = _AuthApi;

  @POST('/auth/login')
  @Extra({skipAuthExtraKey: true})
  Future<LoginResponseDto> login(@Body() LoginRequestDto body);

  @GET('/auth/me')
  Future<UserDto> me(@Extras() Map<String, dynamic> extras);

  @POST('/users/add')
  @Extra({skipAuthExtraKey: true})
  Future<UserDto> register(@Body() RegisterRequestDto body);
}
