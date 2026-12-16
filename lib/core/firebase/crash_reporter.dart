import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'crash_reporter.g.dart';

/// Báo lỗi lên hệ thống crash reporting. Lỗi luôn được log qua Talker ở
/// `bootstrap`, nên bản no-op không cần làm gì thêm.
abstract interface class CrashReporter {
  Future<void> recordError(
    Object error,
    StackTrace? stack, {
    String? reason,
    bool fatal = false,
  });

  Future<void> recordFlutterError(
    FlutterErrorDetails details, {
    bool fatal = false,
  });

  /// Gắn lỗi với user (gọi khi login, `null` khi logout).
  Future<void> setUserId(String? id);

  /// Breadcrumb đi kèm báo cáo lỗi tiếp theo.
  Future<void> log(String message);
}

class FirebaseCrashReporter implements CrashReporter {
  new(this._crashlytics);

  final FirebaseCrashlytics _crashlytics;

  @override
  Future<void> recordError(
    Object error,
    StackTrace? stack, {
    String? reason,
    bool fatal = false,
  }) => _crashlytics.recordError(error, stack, reason: reason, fatal: fatal);

  @override
  Future<void> recordFlutterError(
    FlutterErrorDetails details, {
    bool fatal = false,
  }) => fatal
      ? _crashlytics.recordFlutterFatalError(details)
      : _crashlytics.recordFlutterError(details);

  @override
  Future<void> setUserId(String? id) =>
      _crashlytics.setUserIdentifier(id ?? '');

  @override
  Future<void> log(String message) => _crashlytics.log(message);
}

class NoopCrashReporter implements CrashReporter {
  const new();

  @override
  Future<void> recordError(
    Object error,
    StackTrace? stack, {
    String? reason,
    bool fatal = false,
  }) async {}

  @override
  Future<void> recordFlutterError(
    FlutterErrorDetails details, {
    bool fatal = false,
  }) async {}

  @override
  Future<void> setUserId(String? id) async {}

  @override
  Future<void> log(String message) async {}
}

/// Override trong `bootstrap` theo trạng thái Firebase. Mặc định no-op
/// (test, Firebase chưa cấu hình).
@Riverpod(keepAlive: true)
CrashReporter crashReporter(Ref ref) => const NoopCrashReporter();
