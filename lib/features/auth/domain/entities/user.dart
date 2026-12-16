import 'package:freezed_annotation/freezed_annotation.dart';

part 'user.freezed.dart';

@freezed
abstract class User with _$User {
  const factory({
    /// Id của backend (REST) hoặc Firebase uid.
    required String id,
    required String username,
    required String email,
    required String firstName,
    required String lastName,
    String? avatarUrl,
  }) = _User;

  const new _();

  String get fullName => '$firstName $lastName'.trim();
}

/// Thông tin đăng ký tài khoản.
@freezed
abstract class RegisterParams with _$RegisterParams {
  const factory({
    required String firstName,
    required String lastName,
    required String username,
    required String email,
    required String password,
  }) = _RegisterParams;
}
