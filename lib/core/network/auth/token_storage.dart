import 'dart:async';

import 'package:mobile_flutter_core/core/network/auth/auth_tokens.dart';
import 'package:mobile_flutter_core/core/storage/secure_storage.dart';

/// Lưu token trong [SecureStorage], kèm bản sao trong bộ nhớ để
/// AuthInterceptor không phải đọc Keychain/Keystore ở mỗi request.
class TokenStorage {
  new(this._secure);

  final SecureStorage _secure;
  AuthTokens? _cached;
  bool _loaded = false;
  final _changes = StreamController<AuthTokens?>.broadcast();

  /// Phát mỗi khi token đổi (login, refresh, logout).
  Stream<AuthTokens?> get changes => _changes.stream;

  Future<AuthTokens?> read() async {
    if (_loaded) return _cached;
    final access = await _secure.read(SecureStorageKeys.accessToken);
    final refresh = await _secure.read(SecureStorageKeys.refreshToken);
    _cached = access != null && refresh != null
        ? AuthTokens(accessToken: access, refreshToken: refresh)
        : null;
    _loaded = true;
    return _cached;
  }

  Future<void> save(AuthTokens tokens) async {
    await _secure.write(SecureStorageKeys.accessToken, tokens.accessToken);
    await _secure.write(SecureStorageKeys.refreshToken, tokens.refreshToken);
    _cached = tokens;
    _loaded = true;
    _changes.add(tokens);
  }

  Future<void> clear() async {
    await _secure.delete(SecureStorageKeys.accessToken);
    await _secure.delete(SecureStorageKeys.refreshToken);
    _cached = null;
    _loaded = true;
    _changes.add(null);
  }

  Future<void> dispose() => _changes.close();
}
