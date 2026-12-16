import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:mobile_flutter_core/core/error/app_exception.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'secure_storage.g.dart';

/// Kho lưu giá trị nhạy cảm (token, khoá...). Nằm sau interface để mock
/// được trong test và đổi implementation khi cần.
abstract interface class SecureStorage {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> delete(String key);
  Future<void> deleteAll();
}

/// Key dùng trong [SecureStorage]. Gom về một chỗ để tránh trùng/sai chính tả.
abstract final class SecureStorageKeys {
  static const accessToken = 'auth.access_token';
  static const refreshToken = 'auth.refresh_token';
}

final class FlutterSecureStorageAdapter implements SecureStorage {
  const new(this._storage);

  final FlutterSecureStorage _storage;

  @override
  Future<String?> read(String key) =>
      _wrap(() => _storage.read(key: key), 'read $key');

  @override
  Future<void> write(String key, String value) =>
      _wrap(() => _storage.write(key: key, value: value), 'write $key');

  @override
  Future<void> delete(String key) =>
      _wrap(() => _storage.delete(key: key), 'delete $key');

  @override
  Future<void> deleteAll() => _wrap(_storage.deleteAll, 'deleteAll');

  Future<T> _wrap<T>(Future<T> Function() action, String operation) async {
    try {
      return await action();
    } on Exception catch (error) {
      throw CacheException('SecureStorage $operation failed: $error');
    }
  }
}

@Riverpod(keepAlive: true)
SecureStorage secureStorage(Ref ref) {
  return const FlutterSecureStorageAdapter(
    FlutterSecureStorage(
      // `first_unlock_this_device`: đọc được khi app chạy nền (FCM, refresh
      // token) và không bị sao lưu sang thiết bị khác.
      iOptions: IOSOptions(
        accessibility: KeychainAccessibility.first_unlock_this_device,
      ),
    ),
  );
}
