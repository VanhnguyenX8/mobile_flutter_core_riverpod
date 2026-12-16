import 'dart:async';

import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:talker/talker.dart';

part 'remote_config_service.g.dart';

/// Key của Remote Config. Thêm key mới thì khai báo giá trị mặc định trong
/// [RemoteConfigKeys.defaults] (dùng khi offline / Firebase chưa cấu hình).
abstract final class RemoteConfigKeys {
  /// Version thấp nhất còn được dùng (semver, ví dụ `1.2.0`). App cũ hơn
  /// bị chặn ở màn "Cần cập nhật".
  static const minAppVersion = 'min_app_version';

  /// Link mở store khi cần cập nhật.
  static const updateUrl = 'update_url';

  static const Map<String, Object> defaults = {
    minAppVersion: '0.0.0',
    updateUrl: '',
  };
}

abstract interface class RemoteConfigService {
  /// Tải và kích hoạt giá trị mới. Không ném lỗi: lỗi mạng thì giữ giá trị
  /// đã kích hoạt lần trước (hoặc mặc định).
  Future<void> initialize();

  String getString(String key);

  bool getBool(String key);

  int getInt(String key);
}

class FirebaseRemoteConfigService implements RemoteConfigService {
  new(
    this._config, {
    required this._talker,
    required this._minimumFetchInterval,
    this._fetchTimeout = const Duration(seconds: 5),
  });

  final FirebaseRemoteConfig _config;
  final Talker _talker;
  final Duration _minimumFetchInterval;
  final Duration _fetchTimeout;
  StreamSubscription<RemoteConfigUpdate>? _updates;

  @override
  Future<void> initialize() async {
    try {
      await _config.setDefaults(RemoteConfigKeys.defaults);
      await _config.setConfigSettings(
        RemoteConfigSettings(
          fetchTimeout: _fetchTimeout,
          minimumFetchInterval: _minimumFetchInterval,
        ),
      );
      await _config.fetchAndActivate();
    } on Object catch (error, stack) {
      _talker.handle(error, stack, 'Remote Config fetch failed, using cache');
    }
    // Realtime: giá trị đổi trên console được kích hoạt ngay, áp dụng ở lần
    // đọc tiếp theo.
    _updates ??= _config.onConfigUpdated.listen(
      (_) => unawaited(_config.activate()),
      onError: (Object error, StackTrace stack) =>
          _talker.handle(error, stack, 'Remote Config realtime failed'),
    );
  }

  @override
  String getString(String key) => _config.getString(key);

  @override
  bool getBool(String key) => _config.getBool(key);

  @override
  int getInt(String key) => _config.getInt(key);

  Future<void> dispose() async {
    await _updates?.cancel();
  }
}

/// Chỉ trả giá trị mặc định (Firebase chưa cấu hình, test).
class DefaultsRemoteConfigService implements RemoteConfigService {
  const new([this._values = RemoteConfigKeys.defaults]);

  final Map<String, Object> _values;

  @override
  Future<void> initialize() async {}

  @override
  String getString(String key) => '${_values[key] ?? ''}';

  @override
  bool getBool(String key) => _values[key] == true;

  @override
  int getInt(String key) {
    final value = _values[key];
    return value is int ? value : int.tryParse('$value') ?? 0;
  }
}

/// Override trong `bootstrap` theo trạng thái Firebase.
@Riverpod(keepAlive: true)
RemoteConfigService remoteConfig(Ref ref) =>
    const DefaultsRemoteConfigService();
