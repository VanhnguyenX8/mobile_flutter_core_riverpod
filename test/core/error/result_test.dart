import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_flutter_core/core/error/failure.dart';
import 'package:mobile_flutter_core/core/error/result.dart';

void main() {
  const failure = NetworkFailure(message: 'offline');

  group('Result', () {
    test('Success exposes value', () {
      const Result<int> result = Success(1);

      expect(result.isSuccess, isTrue);
      expect(result.valueOrNull, 1);
      expect(result.failureOrNull, isNull);
    });

    test('Err exposes failure', () {
      const Result<int> result = Err(failure);

      expect(result.isError, isTrue);
      expect(result.valueOrNull, isNull);
      expect(result.failureOrNull, same(failure));
    });

    test('fold calls the matching branch', () {
      const Result<int> ok = Success(2);
      const Result<int> ko = Err(failure);

      expect(ok.fold(onSuccess: (v) => 'v$v', onError: (_) => 'e'), 'v2');
      expect(ko.fold(onSuccess: (v) => 'v$v', onError: (_) => 'e'), 'e');
    });

    test('map transforms only Success', () {
      const Result<int> ok = Success(2);
      const Result<int> ko = Err(failure);

      expect(ok.map((v) => v * 10), const Success(20));
      expect(ko.map((v) => v * 10), const Err<int>(failure));
    });

    test('flatMap chains async operations and short-circuits on Err', () async {
      const Result<int> ok = Success(2);
      const Result<int> ko = Err(failure);
      var calls = 0;

      Future<Result<String>> next(int v) async {
        calls++;
        return Success('n$v');
      }

      expect(await ok.flatMap(next), const Success('n2'));
      expect(await ko.flatMap(next), const Err<String>(failure));
      expect(calls, 1);
    });

    test('supports equality', () {
      expect(const Success(1), const Success(1));
      expect(const Success(1), isNot(const Success(2)));
    });
  });
}
