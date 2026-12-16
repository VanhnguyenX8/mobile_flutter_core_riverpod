import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_performance/firebase_performance.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/foundation.dart';
import 'package:mobile_flutter_core/core/config/flavor_config.dart';
import 'package:mobile_flutter_core/core/firebase/analytics_service.dart';
import 'package:mobile_flutter_core/core/firebase/crash_reporter.dart';
import 'package:mobile_flutter_core/core/firebase/performance_service.dart';
import 'package:mobile_flutter_core/core/firebase/remote_config_service.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:talker/talker.dart';

part 'firebase_setup.g.dart';

/// Các service Firebase đã khởi tạo, hoặc bản no-op khi Firebase chưa được
/// cấu hình cho flavor.
final class FirebaseServices {
  const new({
    required this.enabled,
    required this.crashReporter,
    required this.analytics,
    required this.remoteConfig,
    required this.performance,
  });

  factory disabled(Talker talker) => FirebaseServices(
    enabled: false,
    crashReporter: const NoopCrashReporter(),
    analytics: LogAnalyticsService(talker),
    remoteConfig: const DefaultsRemoteConfigService(),
    performance: const NoopPerformanceService(),
  );

  final bool enabled;
  final CrashReporter crashReporter;
  final AnalyticsService analytics;
  final RemoteConfigService remoteConfig;
  final PerformanceService performance;
}

/// Khởi tạo Firebase theo flavor: Core, App Check, Crashlytics, Analytics,
/// Performance, Firestore (offline persistence), Remote Config.
///
/// [options] là `DefaultFirebaseOptions.currentPlatform` của flavor. Chưa
/// chạy `flutterfire configure` thì getter đó ném [UnsupportedError] và app
/// chạy tiếp không có Firebase. Lỗi khởi tạo khác cũng không chặn app.
Future<FirebaseServices> setUpFirebase({
  required FirebaseOptions Function() options,
  required FlavorConfig config,
  required Talker talker,
}) async {
  final FirebaseOptions resolved;
  try {
    resolved = options();
    // File options placeholder ném UnsupportedError (giống code flutterfire
    // sinh cho platform chưa cấu hình): đây là tín hiệu tắt Firebase.
    // ignore: avoid_catching_errors
  } on UnsupportedError catch (error) {
    talker.warning('Firebase disabled: ${error.message}');
    return FirebaseServices.disabled(talker);
  }

  try {
    await Firebase.initializeApp(options: resolved);
    final production = config.flavor.isProduction;

    // App Check: dev/staging dùng debug provider (đăng ký debug token trên
    // console, xem docs/firebase.md), prod dùng attestation thật.
    await FirebaseAppCheck.instance.activate(
      providerAndroid: production
          ? const AndroidPlayIntegrityProvider()
          : const AndroidDebugProvider(),
      providerApple: production
          ? const AppleAppAttestWithDeviceCheckFallbackProvider()
          : const AppleDebugProvider(),
    );

    // Không gửi crash khi đang debug (lỗi vẫn hiện trong Talker).
    await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(
      !kDebugMode,
    );
    await FirebasePerformance.instance.setPerformanceCollectionEnabled(
      !kDebugMode,
    );
    await FirebaseAnalytics.instance.setAnalyticsCollectionEnabled(!kDebugMode);

    FirebaseFirestore.instance.settings = const Settings(
      persistenceEnabled: true,
      cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
    );

    final remoteConfig = FirebaseRemoteConfigService(
      FirebaseRemoteConfig.instance,
      talker: talker,
      minimumFetchInterval: production
          ? const Duration(hours: 1)
          : const Duration(minutes: 5),
    );
    await remoteConfig.initialize();

    talker.info('Firebase initialized (${resolved.projectId})');
    return FirebaseServices(
      enabled: true,
      crashReporter: FirebaseCrashReporter(FirebaseCrashlytics.instance),
      analytics: FirebaseAnalyticsService(FirebaseAnalytics.instance),
      remoteConfig: remoteConfig,
      performance: FirebasePerformanceService(FirebasePerformance.instance),
    );
  } on Object catch (error, stack) {
    talker.handle(error, stack, 'Firebase init failed, continuing without it');
    return FirebaseServices.disabled(talker);
  }
}

/// `true` khi Firebase đã khởi tạo thành công. Override trong `bootstrap`.
@Riverpod(keepAlive: true)
bool firebaseEnabled(Ref ref) => false;

/// Firestore (offline persistence đã bật trong [setUpFirebase]). Feature truy
/// cập qua repository, không gọi trực tiếp từ UI.
///
/// Ném [StateError] khi Firebase chưa bật, để repository dùng Firestore báo
/// lỗi rõ ràng thay vì treo.
@Riverpod(keepAlive: true)
FirebaseFirestore firestore(Ref ref) {
  if (!ref.watch(firebaseEnabledProvider)) {
    throw StateError('Firestore cần Firebase đã cấu hình (docs/firebase.md).');
  }
  return FirebaseFirestore.instance;
}
