import 'package:json_annotation/json_annotation.dart';

part 'auth_dtos.g.dart';

/// Body của `POST /auth/login` (dummyjson.com/docs/auth).
@JsonSerializable(createFactory: false)
class LoginRequestDto {
  const new({
    required this.username,
    required this.password,
    this.expiresInMins = 30,
  });

  final String username;
  final String password;

  /// Thời hạn access token. Refresh token tự lo phần gia hạn.
  final int expiresInMins;

  Map<String, dynamic> toJson() => _$LoginRequestDtoToJson(this);
}

/// Response của `POST /auth/login`: thông tin user kèm cặp token.
@JsonSerializable(createToJson: false)
class LoginResponseDto {
  const new({
    required this.id,
    required this.username,
    required this.email,
    required this.firstName,
    required this.lastName,
    required this.accessToken,
    required this.refreshToken,
    this.image,
  });

  factory fromJson(Map<String, dynamic> json) =>
      _$LoginResponseDtoFromJson(json);

  final int id;
  final String username;
  final String email;
  final String firstName;
  final String lastName;
  final String? image;
  final String accessToken;
  final String refreshToken;

  UserDto get user => UserDto(
    id: id,
    username: username,
    email: email,
    firstName: firstName,
    lastName: lastName,
    image: image,
  );
}

/// User của `GET /auth/me`. Cũng dùng để lưu user cục bộ (JSON).
@JsonSerializable()
class UserDto {
  const new({
    required this.id,
    required this.username,
    required this.email,
    required this.firstName,
    required this.lastName,
    this.image,
  });

  factory fromJson(Map<String, dynamic> json) => _$UserDtoFromJson(json);

  final int id;
  final String username;
  final String email;
  final String firstName;
  final String lastName;
  final String? image;

  Map<String, dynamic> toJson() => _$UserDtoToJson(this);
}

/// Body của `POST /users/add`.
@JsonSerializable(createFactory: false)
class RegisterRequestDto {
  const new({
    required this.firstName,
    required this.lastName,
    required this.username,
    required this.email,
    required this.password,
  });

  final String firstName;
  final String lastName;
  final String username;
  final String email;
  final String password;

  Map<String, dynamic> toJson() => _$RegisterRequestDtoToJson(this);
}
