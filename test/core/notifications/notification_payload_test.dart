import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_flutter_core/core/notifications/notification_payload.dart';

void main() {
  test('fromRemoteData splits type/route from params', () {
    final payload = NotificationPayload.fromRemoteData({
      'type': 'product',
      'id': '42',
      'campaign': 7,
    });

    expect(payload.type, 'product');
    expect(payload.route, isNull);
    expect(payload.params, {'id': '42', 'campaign': '7'});
  });

  test('fromRemoteData falls back to the default type', () {
    final payload = NotificationPayload.fromRemoteData({'route': '/settings'});

    expect(payload.type, NotificationPayload.defaultType);
    expect(payload.route, '/settings');
  });

  test('encode and decode round-trip', () {
    const payload = NotificationPayload(
      type: 'product',
      route: '/products/1',
      params: {'id': '1'},
    );

    expect(NotificationPayload.decode(payload.encode()), payload);
  });

  test('decode returns null for broken payloads', () {
    expect(NotificationPayload.decode(null), isNull);
    expect(NotificationPayload.decode(''), isNull);
    expect(NotificationPayload.decode('not json'), isNull);
    expect(NotificationPayload.decode('[1, 2]'), isNull);
  });

  test('decode tolerates wrong value types', () {
    final payload = NotificationPayload.decode(
      '{"type": 3, "route": null, "params": {"id": 5}}',
    );

    expect(payload, const NotificationPayload(params: {'id': '5'}));
  });
}
