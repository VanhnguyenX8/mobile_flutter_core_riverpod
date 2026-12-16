import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_flutter_core/core/notifications/notification_service.dart';
import 'package:mobile_flutter_core/core/notifications/notification_topics.dart';
import 'package:mobile_flutter_core/core/storage/key_value_store.dart';

import '../../helpers/fakes.dart';

void main() {
  late MemoryKeyValueStore store;
  late FakeNotificationService service;
  late ProviderContainer container;

  setUp(() {
    store = MemoryKeyValueStore();
    service = FakeNotificationService(pushAvailable: true);
    container = ProviderContainer(
      overrides: [
        keyValueStoreProvider.overrideWithValue(store),
        notificationServiceProvider.overrideWithValue(service),
      ],
      retry: (_, _) => null,
    );
    addTearDown(container.dispose);
  });

  test('uses defaults until the user chooses', () async {
    final topics = await container.read(notificationTopicsProvider.future);

    expect(topics, {NotificationTopic.productUpdates});
  });

  test('sync subscribes enabled topics and unsubscribes the rest', () async {
    service.subscribedTopics.add('promotions');

    await container.read(notificationTopicsProvider.notifier).sync();

    expect(service.subscribedTopics, {'product_updates'});
  });

  test('setEnabled saves the choice and updates the subscription', () async {
    final notifier = container.read(notificationTopicsProvider.notifier);

    await notifier.setEnabled(NotificationTopic.promotions, enabled: true);

    expect(container.read(notificationTopicsProvider).value, {
      NotificationTopic.productUpdates,
      NotificationTopic.promotions,
    });
    expect(store.data['notifications.topic.promotions'], isTrue);
    expect(service.subscribedTopics, contains('promotions'));
  });
}
