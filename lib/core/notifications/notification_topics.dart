import 'package:mobile_flutter_core/core/logging/app_logger.dart';
import 'package:mobile_flutter_core/core/notifications/notification_service.dart';
import 'package:mobile_flutter_core/core/storage/key_value_store.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'notification_topics.g.dart';

/// Topic FCM user có thể bật/tắt trong Cài đặt. [id] là tên topic phía
/// server (`[a-zA-Z0-9-_.~%]+`).
enum NotificationTopic {
  productUpdates(id: 'product_updates', enabledByDefault: true),
  promotions(id: 'promotions', enabledByDefault: false);

  new({required this.id, required this.enabledByDefault});

  final String id;
  final bool enabledByDefault;

  String get _preferenceKey => 'notifications.topic.$id';
}

/// Lựa chọn topic của user (lưu trong [KeyValueStore], bị xoá khi logout
/// cùng dữ liệu user) và đồng bộ subscribe với FCM.
@Riverpod(keepAlive: true)
class NotificationTopics extends _$NotificationTopics {
  @override
  Future<Set<NotificationTopic>> build() async {
    final store = ref.watch(keyValueStoreProvider);
    return {
      for (final topic in NotificationTopic.values)
        if (await store.getBool(topic._preferenceKey) ?? topic.enabledByDefault)
          topic,
    };
  }

  Future<void> setEnabled(
    NotificationTopic topic, {
    required bool enabled,
  }) async {
    final current = await future;
    state = AsyncData({
      ...current.where((t) => t != topic),
      if (enabled) topic,
    });
    await ref
        .read(keyValueStoreProvider)
        .setBool(topic._preferenceKey, value: enabled);
    await _apply(topic, enabled: enabled);
  }

  /// Subscribe lại toàn bộ theo lựa chọn đã lưu (gọi sau khi đăng nhập:
  /// topic gắn với push token, token mới thì phải subscribe lại).
  Future<void> sync() async {
    if (!ref.read(notificationServiceProvider).pushAvailable) return;
    final enabled = await future;
    for (final topic in NotificationTopic.values) {
      await _apply(topic, enabled: enabled.contains(topic));
    }
  }

  Future<void> _apply(NotificationTopic topic, {required bool enabled}) async {
    final service = ref.read(notificationServiceProvider);
    if (!service.pushAvailable) return;
    try {
      if (enabled) {
        await service.subscribeToTopic(topic.id);
      } else {
        await service.unsubscribeFromTopic(topic.id);
      }
    } on Object catch (error, stack) {
      // Không chặn UI: lần sync sau (đăng nhập lại) sẽ áp dụng lại.
      ref
          .read(talkerProvider)
          .handle(error, stack, 'Topic ${topic.id} sync failed');
    }
  }
}
