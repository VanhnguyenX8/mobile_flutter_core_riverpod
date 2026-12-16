import 'dart:convert';

import 'package:mobile_flutter_core/core/storage/key_value_store.dart';
import 'package:mobile_flutter_core/features/auth/data/dtos/auth_dtos.dart';

/// Lưu thông tin user (không nhạy cảm) để mở app offline vẫn biết ai đang
/// đăng nhập. Token nằm ở `TokenStorage` (secure storage), không ở đây.
///
/// Key này bị xoá khi logout, vì `SessionManager` xoá mọi preference trừ
/// cài đặt giao diện.
class AuthLocalDataSource {
  new(this._store);

  final KeyValueStore _store;

  static const userKey = 'auth.current_user';

  /// `null` khi chưa lưu, hoặc dữ liệu hỏng (coi như chưa có).
  Future<UserDto?> readUser() async {
    final raw = await _store.getString(userKey);
    if (raw == null) return null;
    try {
      return UserDto.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } on Object {
      await _store.remove(userKey);
      return null;
    }
  }

  Future<void> saveUser(UserDto user) =>
      _store.setString(userKey, jsonEncode(user.toJson()));
}
