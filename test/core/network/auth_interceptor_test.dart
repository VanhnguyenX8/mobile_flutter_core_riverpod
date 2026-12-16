import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_flutter_core/core/error/app_exception.dart';
import 'package:mobile_flutter_core/core/network/auth/auth_interceptor.dart';
import 'package:mobile_flutter_core/core/network/auth/auth_tokens.dart';
import 'package:mobile_flutter_core/core/network/auth/token_refresher.dart';
import 'package:mobile_flutter_core/core/network/auth/token_storage.dart';

import '../../helpers/fake_http_adapter.dart';
import '../../helpers/fakes.dart';

class _FakeRefresher implements TokenRefresher {
  int calls = 0;
  bool reject = false;
  bool networkError = false;
  final gate = Completer<void>();

  @override
  Future<AuthTokens> refresh(String refreshToken) async {
    calls++;
    await gate.future;
    if (reject) throw const UnauthorizedException('rejected');
    if (networkError) throw const NetworkException('offline');
    return AuthTokens(accessToken: 'new-$calls', refreshToken: 'r2');
  }
}

void main() {
  late Dio dio;
  late FakeHttpAdapter adapter;
  late TokenStorage tokens;
  late _FakeRefresher refresher;
  late int sessionExpiredCalls;

  setUp(() async {
    dio = Dio(BaseOptions(baseUrl: 'https://api.test'));
    // Server chỉ chấp nhận token bắt đầu bằng "new-".
    adapter = FakeHttpAdapter((o) async {
      final auth = o.headers['Authorization'] as String?;
      return auth != null && auth.startsWith('Bearer new-')
          ? jsonBody({'path': o.path})
          : jsonBody({'code': 'TOKEN_EXPIRED'}, status: 401);
    });
    dio.httpClientAdapter = adapter;
    tokens = TokenStorage(MemorySecureStorage());
    await tokens.save(const AuthTokens(accessToken: 'old', refreshToken: 'r1'));
    refresher = _FakeRefresher();
    sessionExpiredCalls = 0;
    dio.interceptors.add(
      AuthInterceptor(
        dio: dio,
        tokens: tokens,
        refresher: refresher,
        onSessionExpired: () async => sessionExpiredCalls++,
      ),
    );
  });

  test('attaches the bearer token', () async {
    await tokens.save(
      const AuthTokens(accessToken: 'new-0', refreshToken: 'r1'),
    );

    await dio.get<dynamic>('/me');

    expect(adapter.requests.single.headers['Authorization'], 'Bearer new-0');
  });

  test('skips the token when skipAuth extra is set', () async {
    adapter.handler = (o) async => jsonBody({});

    await dio.get<dynamic>(
      '/public',
      options: Options(extra: {skipAuthExtraKey: true}),
    );

    expect(adapter.requests.single.headers.containsKey('Authorization'), false);
  });

  test('concurrent 401s trigger exactly one refresh, then retry all', () async {
    final futures = [
      for (var i = 0; i < 5; i++) dio.get<Map<String, dynamic>>('/items/$i'),
    ];
    // Cho cả 5 request nhận 401 trước khi refresh xong.
    await pumpEventQueue();
    refresher.gate.complete();

    final responses = await Future.wait(futures);

    expect(refresher.calls, 1);
    expect(responses.map((r) => r.statusCode), everyElement(200));
    expect((await tokens.read())?.accessToken, 'new-1');
    expect(sessionExpiredCalls, 0);
  });

  test('rejected refresh clears tokens and expires the session', () async {
    refresher
      ..reject = true
      ..gate.complete();

    await expectLater(
      dio.get<dynamic>('/me'),
      throwsA(
        isA<DioException>().having(
          (e) => e.error,
          'error',
          isA<UnauthorizedException>(),
        ),
      ),
    );
    expect(await tokens.read(), isNull);
    expect(sessionExpiredCalls, 1);
  });

  test('network error during refresh keeps the session', () async {
    refresher
      ..networkError = true
      ..gate.complete();

    await expectLater(dio.get<dynamic>('/me'), throwsA(isA<DioException>()));
    expect((await tokens.read())?.accessToken, 'old');
    expect(sessionExpiredCalls, 0);
  });
}
