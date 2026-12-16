import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_flutter_core/core/error/app_exception.dart';
import 'package:mobile_flutter_core/core/error/failure.dart';
import 'package:mobile_flutter_core/core/error/failure_mapper.dart';
import 'package:mobile_flutter_core/core/error/result.dart';

void main() {
  final stack = StackTrace.current;

  group('mapExceptionToFailure', () {
    test('maps AppException subclasses', () {
      expect(
        mapExceptionToFailure(const NetworkException(), stack),
        isA<NetworkFailure>(),
      );
      expect(
        mapExceptionToFailure(const UnauthorizedException(), stack),
        isA<UnauthorizedFailure>(),
      );
      expect(
        mapExceptionToFailure(const CacheException(), stack),
        isA<CacheFailure>(),
      );
    });

    test('keeps server status and error code', () {
      final failure = mapExceptionToFailure(
        const ServerException(statusCode: 422, errorCode: 'EMAIL_TAKEN'),
        stack,
      );

      expect(
        failure,
        isA<ServerFailure>()
            .having((f) => f.statusCode, 'statusCode', 422)
            .having((f) => f.errorCode, 'errorCode', 'EMAIL_TAKEN'),
      );
    });

    test('maps socket and timeout errors to NetworkFailure', () {
      expect(
        mapExceptionToFailure(const SocketException('x'), stack),
        isA<NetworkFailure>(),
      );
      expect(
        mapExceptionToFailure(TimeoutException('x'), stack),
        isA<NetworkFailure>(),
      );
    });

    test('maps FormatException to ServerFailure', () {
      expect(
        mapExceptionToFailure(const FormatException('bad json'), stack),
        isA<ServerFailure>(),
      );
    });

    test('passes through an existing Failure', () {
      const failure = CacheFailure(message: 'x');

      expect(mapExceptionToFailure(failure, stack), same(failure));
    });

    test('maps anything else to UnknownFailure keeping the cause', () {
      final error = StateError('boom');
      final failure = mapExceptionToFailure(error, stack);

      expect(failure, isA<UnknownFailure>());
      expect(failure.cause, same(error));
      expect(failure.stackTrace, same(stack));
    });
  });

  group('guard', () {
    test('wraps the value in Success', () async {
      expect(await guard(() async => 42), const Success(42));
    });

    test('wraps thrown errors in Err', () async {
      final result = await guard<int>(
        () async => throw const NetworkException(),
      );

      expect(result.failureOrNull, isA<NetworkFailure>());
    });

    test('guardSync works synchronously', () {
      expect(guardSync(() => 1), const Success(1));
      expect(
        guardSync<int>(() => throw const CacheException()).failureOrNull,
        isA<CacheFailure>(),
      );
    });
  });
}
