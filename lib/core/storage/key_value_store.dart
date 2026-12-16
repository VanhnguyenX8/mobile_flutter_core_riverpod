import 'package:mobile_flutter_core/core/error/app_exception.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'key_value_store.g.dart';

/// Kho key-value không nhạy cảm (cài đặt, cờ onboarding...).
abstract interface class KeyValueStore {
  Future<String?> getString(String key);
  Future<void> setString(String key, String value);
  Future<bool?> getBool(String key);
  Future<void> setBool(String key, {required bool value});
  Future<int?> getInt(String key);
  Future<void> setInt(String key, int value);
  Future<void> remove(String key);

  /// Xoá toàn bộ, trừ các key trong [keep] (ví dụ giữ ngôn ngữ khi logout).
  Future<void> clear({Set<String> keep = const {}});
}

/// Key dùng trong [KeyValueStore].
abstract final class PreferenceKeys {
  static const themeMode = 'settings.theme_mode';
  static const locale = 'settings.locale';

  /// Đã giải thích quyền thông báo (Android): giữ sau logout để không hỏi
  /// lại mỗi lần đăng nhập.
  static const notificationRationaleShown = 'notifications.rationale_shown';
}

/// Implementation trên [SharedPreferencesAsync]: không cache trong bộ nhớ,
/// luôn đọc từ native, nên an toàn khi nhiều isolate cùng ghi (ví dụ
/// background handler của FCM).
final class SharedPreferencesKeyValueStore implements KeyValueStore {
  new(this._prefs);

  final SharedPreferencesAsync _prefs;

  @override
  Future<String?> getString(String key) => _wrap(() => _prefs.getString(key));

  @override
  Future<void> setString(String key, String value) =>
      _wrap(() => _prefs.setString(key, value));

  @override
  Future<bool?> getBool(String key) => _wrap(() => _prefs.getBool(key));

  @override
  Future<void> setBool(String key, {required bool value}) =>
      _wrap(() => _prefs.setBool(key, value));

  @override
  Future<int?> getInt(String key) => _wrap(() => _prefs.getInt(key));

  @override
  Future<void> setInt(String key, int value) =>
      _wrap(() => _prefs.setInt(key, value));

  @override
  Future<void> remove(String key) => _wrap(() => _prefs.remove(key));

  @override
  Future<void> clear({Set<String> keep = const {}}) => _wrap(() async {
    if (keep.isEmpty) {
      await _prefs.clear();
      return;
    }
    final keys = await _prefs.getKeys();
    await _prefs.clear(allowList: keys.difference(keep));
  });

  Future<T> _wrap<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on Exception catch (error) {
      throw CacheException('KeyValueStore failed: $error');
    }
  }
}

@Riverpod(keepAlive: true)
KeyValueStore keyValueStore(Ref ref) =>
    SharedPreferencesKeyValueStore(SharedPreferencesAsync());
