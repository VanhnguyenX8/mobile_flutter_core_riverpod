import 'package:firebase_performance/firebase_performance.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'performance_service.g.dart';

/// Đo thời gian của một đoạn code (custom trace).
///
/// ```dart
/// final page = await ref.read(performanceServiceProvider)
///     .trace('products_first_page', () => repository.getPage(...));
/// ```
abstract interface class PerformanceService {
  Future<T> trace<T>(String name, Future<T> Function() body);
}

class FirebasePerformanceService implements PerformanceService {
  new(this._performance);

  final FirebasePerformance _performance;

  @override
  Future<T> trace<T>(String name, Future<T> Function() body) async {
    final trace = _performance.newTrace(name);
    await trace.start();
    try {
      return await body();
    } finally {
      await trace.stop();
    }
  }
}

class NoopPerformanceService implements PerformanceService {
  const new();

  @override
  Future<T> trace<T>(String name, Future<T> Function() body) => body();
}

/// Override trong `bootstrap` theo trạng thái Firebase.
@Riverpod(keepAlive: true)
PerformanceService performanceService(Ref ref) =>
    const NoopPerformanceService();
