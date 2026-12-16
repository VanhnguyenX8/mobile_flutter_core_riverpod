import 'dart:async';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:mobile_flutter_core/core/notifications/notification_channel.dart';
import 'package:mobile_flutter_core/core/notifications/notification_payload.dart';
import 'package:mobile_flutter_core/core/notifications/notification_service.dart';
import 'package:mobile_flutter_core/core/storage/key_value_store.dart';
import 'package:mobile_flutter_core/core/storage/secure_storage.dart';

/// [SecureStorage] trong bộ nhớ cho test.
class MemorySecureStorage implements SecureStorage {
  final data = <String, String>{};

  @override
  Future<String?> read(String key) async => data[key];

  @override
  Future<void> write(String key, String value) async => data[key] = value;

  @override
  Future<void> delete(String key) async => data.remove(key);

  @override
  Future<void> deleteAll() async => data.clear();
}

/// [KeyValueStore] trong bộ nhớ cho test.
class MemoryKeyValueStore implements KeyValueStore {
  final data = <String, Object>{};

  @override
  Future<String?> getString(String key) async => data[key] as String?;

  @override
  Future<void> setString(String key, String value) async => data[key] = value;

  @override
  Future<bool?> getBool(String key) async => data[key] as bool?;

  @override
  Future<void> setBool(String key, {required bool value}) async =>
      data[key] = value;

  @override
  Future<int?> getInt(String key) async => data[key] as int?;

  @override
  Future<void> setInt(String key, int value) async => data[key] = value;

  @override
  Future<void> remove(String key) async => data.remove(key);

  @override
  Future<void> clear({Set<String> keep = const {}}) async =>
      data.removeWhere((key, _) => !keep.contains(key));
}

/// [NotificationService] cho test: ghi lại lời gọi, không chạm platform.
class FakeNotificationService implements NotificationService {
  new({
    this.status = NotificationAuthorization.authorized,
    this.pushAvailable = false,
    this.token,
    this.launchPayload,
  });

  NotificationAuthorization status;
  @override
  bool pushAvailable;
  String? token;
  NotificationPayload? launchPayload;

  final tapController = StreamController<NotificationPayload>.broadcast();
  final tokenRefreshController = StreamController<String>.broadcast();
  final subscribedTopics = <String>{};
  final shown = <int, String>{};
  final scheduled = <int, DateTime>{};
  int permissionRequests = 0;
  int deletedTokens = 0;

  @override
  Stream<NotificationPayload> get taps => tapController.stream;

  @override
  NotificationPayload? takeLaunchPayload() {
    final payload = launchPayload;
    launchPayload = null;
    return payload;
  }

  @override
  Future<NotificationAuthorization> authorization() async => status;

  @override
  Future<NotificationAuthorization> requestPermission({
    bool provisional = false,
  }) async {
    permissionRequests++;
    return status = provisional
        ? NotificationAuthorization.provisional
        : NotificationAuthorization.authorized;
  }

  @override
  Future<bool> openSystemSettings() async => true;

  @override
  Future<void> show({
    required int id,
    required String title,
    String? body,
    AppNotificationChannel channel = AppNotificationChannel.general,
    NotificationPayload? payload,
  }) async => shown[id] = title;

  @override
  Future<void> scheduleReminder({
    required int id,
    required String title,
    required DateTime at,
    String? body,
    NotificationPayload? payload,
    DateTimeComponents? repeat,
  }) async => scheduled[id] = at;

  @override
  Future<void> cancel(int id) async {
    shown.remove(id);
    scheduled.remove(id);
  }

  @override
  Future<void> cancelAll() async {
    shown.clear();
    scheduled.clear();
  }

  @override
  Future<String?> getPushToken() async => token;

  @override
  Stream<String> get onPushTokenRefresh => tokenRefreshController.stream;

  @override
  Future<void> deletePushToken() async {
    deletedTokens++;
    token = null;
  }

  @override
  Future<void> subscribeToTopic(String topic) async =>
      subscribedTopics.add(topic);

  @override
  Future<void> unsubscribeFromTopic(String topic) async =>
      subscribedTopics.remove(topic);
}
