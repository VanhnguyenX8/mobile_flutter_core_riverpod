import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_flutter_core/core/notifications/push_token_registrar.dart';
import 'package:talker/talker.dart';

import '../../helpers/fake_http_adapter.dart';
import '../../helpers/fakes.dart';

void main() {
  late FakeHttpAdapter adapter;
  late FakeNotificationService service;
  late PushTokenRegistrar registrar;

  setUp(() {
    adapter = FakeHttpAdapter((_) async => jsonBody(null));
    service = FakeNotificationService(pushAvailable: true, token: 'token-1');
    registrar = PushTokenRegistrar(
      service: service,
      dio: Dio(BaseOptions(baseUrl: 'https://api.test'))
        ..httpClientAdapter = adapter,
      talker: Talker(settings: TalkerSettings(useConsoleLogs: false)),
    );
  });

  tearDown(() => registrar.dispose());

  test('register sends the current token once', () async {
    await registrar.register();
    await registrar.register();

    expect(adapter.calls, 1);
    final request = adapter.requests.single;
    expect(request.method, 'POST');
    expect(request.path, '/devices');
    expect(jsonDecode(jsonEncode(request.data)), {
      'token': 'token-1',
      'platform': 'android',
    });
    expect(registrar.registeredToken, 'token-1');
  });

  test('a refreshed token is sent to the backend', () async {
    await registrar.register();
    service.tokenRefreshController.add('token-2');
    await pumpEventQueue();

    expect(adapter.calls, 2);
    expect(registrar.registeredToken, 'token-2');
  });

  test('unregister deletes on the backend, then the local token', () async {
    await registrar.register();
    await registrar.unregister();

    final request = adapter.requests.last;
    expect(request.method, 'DELETE');
    expect(request.path, '/devices/token-1');
    expect(service.deletedTokens, 1);
    expect(registrar.registeredToken, isNull);
  });

  test('backend errors do not throw', () async {
    adapter.handler = offline;

    await registrar.register();

    expect(registrar.registeredToken, isNull);
  });

  test('does nothing without push', () async {
    service.pushAvailable = false;

    await registrar.register();
    await registrar.unregister();

    expect(adapter.calls, 0);
    expect(service.deletedTokens, 0);
  });
}
