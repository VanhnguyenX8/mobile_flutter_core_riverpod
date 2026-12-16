import 'dart:async';

import 'package:mobile_flutter_core/core/database/app_database.dart';
import 'package:mobile_flutter_core/core/network/auth/token_storage.dart';
import 'package:mobile_flutter_core/core/storage/key_value_store.dart';
import 'package:talker/talker.dart';

enum SessionEvent {
  /// Refresh token bị từ chối: user bị đăng xuất ngoài ý muốn.
  expired,

  /// User chủ động đăng xuất.
  loggedOut,
}

/// Kết thúc phiên đăng nhập và dọn sạch dữ liệu của user:
/// token, toàn bộ DB (dữ liệu offline + HTTP cache + sync metadata) và
/// preferences (trừ cài đặt giao diện).
///
/// Router (Phase 6) nghe [events] để điều hướng về màn Login.
class SessionManager {
  new({
    required this._tokens,
    required this._database,
    required this._preferences,
    required this._talker,
  });

  final TokenStorage _tokens;
  final AppDatabase _database;
  final KeyValueStore _preferences;
  final Talker _talker;
  final _events = StreamController<SessionEvent>.broadcast();
  Future<void>? _ending;

  /// Key preferences được giữ lại sau logout (cài đặt của máy, không của user).
  static const Set<String> keptPreferenceKeys = {
    PreferenceKeys.themeMode,
    PreferenceKeys.locale,
    PreferenceKeys.notificationRationaleShown,
  };

  Stream<SessionEvent> get events => _events.stream;

  Future<void> expire() => _end(SessionEvent.expired);

  Future<void> logout() => _end(SessionEvent.loggedOut);

  /// Nhiều request cùng hết phiên chỉ dọn dữ liệu một lần.
  Future<void> _end(SessionEvent event) {
    return _ending ??= _clearUserData(event).whenComplete(() => _ending = null);
  }

  Future<void> _clearUserData(SessionEvent event) async {
    _talker.info('Ending session: ${event.name}');
    await _run('tokens', _tokens.clear);
    await _run('database', _database.clearAllData);
    await _run(
      'preferences',
      () => _preferences.clear(keep: keptPreferenceKeys),
    );
    _events.add(event);
  }

  /// Một bước dọn lỗi thì vẫn chạy tiếp các bước còn lại.
  Future<void> _run(String step, Future<void> Function() action) async {
    try {
      await action();
    } on Object catch (error, stack) {
      _talker.handle(error, stack, 'Session cleanup failed: $step');
    }
  }

  Future<void> dispose() => _events.close();
}
