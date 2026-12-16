import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_flutter_core/app/notifications/notification_router.dart';
import 'package:mobile_flutter_core/core/notifications/notification_payload.dart';

void main() {
  test('product payload opens the product detail', () {
    const payload = NotificationPayload(type: 'product', params: {'id': '42'});

    expect(notificationLocation(payload), '/products/42');
  });

  test('product payload without a valid id falls back to route', () {
    const payload = NotificationPayload(
      type: 'product',
      route: '/',
      params: {'id': 'abc'},
    );

    expect(notificationLocation(payload), '/');
  });

  test('internal routes are allowed', () {
    const payload = NotificationPayload(type: 'route', route: '/settings');

    expect(notificationLocation(payload), '/settings');
  });

  test('external or malformed routes are ignored', () {
    for (final route in [
      'https://evil.test',
      '//evil.test/x',
      'settings',
      null,
    ]) {
      expect(
        notificationLocation(NotificationPayload(type: 'route', route: route)),
        isNull,
        reason: '$route',
      );
    }
  });
}
