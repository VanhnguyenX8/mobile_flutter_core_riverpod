import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_flutter_core/core/error/failure.dart';
import 'package:mobile_flutter_core/core/error/failure_mapper.dart';
import 'package:mobile_flutter_core/core/network/interceptors/error_interceptor.dart';
import 'package:mobile_flutter_core/core/network/interceptors/retry.dart';
import 'package:mobile_flutter_core/core/network/security/certificate_pinning.dart';

import '../../helpers/fake_http_adapter.dart';

void main() {
  group('ErrorInterceptor + mapExceptionToFailure', () {
    late Dio dio;
    late FakeHttpAdapter adapter;

    setUp(() {
      dio = Dio(BaseOptions(baseUrl: 'https://api.test'));
      adapter = FakeHttpAdapter(offline);
      dio
        ..httpClientAdapter = adapter
        ..interceptors.add(ErrorInterceptor());
    });

    Future<Failure> failureOf(Future<void> Function() call) async {
      final result = await guard(call);
      return result.failureOrNull!;
    }

    test('connection error -> NetworkFailure', () async {
      expect(
        await failureOf(() => dio.get<dynamic>('/x')),
        isA<NetworkFailure>(),
      );
    });

    test('500 with backend body -> ServerFailure with code', () async {
      adapter.handler = (_) async =>
          jsonBody({'code': 'BOOM', 'message': 'down'}, status: 500);

      expect(
        await failureOf(() => dio.get<dynamic>('/x')),
        isA<ServerFailure>()
            .having((f) => f.statusCode, 'status', 500)
            .having((f) => f.errorCode, 'code', 'BOOM')
            .having((f) => f.message, 'message', 'down'),
      );
    });

    test('401 -> UnauthorizedFailure', () async {
      adapter.handler = (_) async => jsonBody({}, status: 401);

      expect(
        await failureOf(() => dio.get<dynamic>('/x')),
        isA<UnauthorizedFailure>(),
      );
    });
  });

  group('shouldRetry', () {
    DioException error(String method, {int? status, DioExceptionType? type}) {
      final options = RequestOptions(path: '/x', method: method);
      return DioException(
        requestOptions: options,
        type: type ?? DioExceptionType.badResponse,
        response: status == null
            ? null
            : Response<void>(requestOptions: options, statusCode: status),
      );
    }

    test('retries idempotent requests on transient failures', () async {
      expect(await shouldRetry(error('GET', status: 503), 1), isTrue);
      expect(
        await shouldRetry(
          error('PUT', type: DioExceptionType.connectionError),
          1,
        ),
        isTrue,
      );
    });

    test('never retries POST or client errors', () async {
      expect(await shouldRetry(error('POST', status: 503), 1), isFalse);
      expect(await shouldRetry(error('GET', status: 400), 1), isFalse);
    });

    test('respects disableRetry extra', () async {
      final e = error('GET', status: 503);
      e.requestOptions.extra[disableRetryExtraKey] = true;

      expect(await shouldRetry(e, 1), isFalse);
    });
  });

  test('isPinned compares base64 SHA-256 of the DER bytes', () {
    // sha256("abc") = ungWv48Bz+pBQUDeXa4iI7ADYaOWF3qctBD/YfIAFa0=
    const pin = 'ungWv48Bz+pBQUDeXa4iI7ADYaOWF3qctBD/YfIAFa0=';

    expect(isPinned('abc'.codeUnits, {pin}), isTrue);
    expect(isPinned('abd'.codeUnits, {pin}), isFalse);
    expect(isPinned(null, {pin}), isFalse);
  });
}
