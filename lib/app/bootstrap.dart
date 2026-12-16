import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_flutter_core/app/app.dart';
import 'package:mobile_flutter_core/app/settings/app_settings.dart';
import 'package:mobile_flutter_core/app/startup/app_update.dart';
import 'package:mobile_flutter_core/core/config/flavor_config.dart';
import 'package:mobile_flutter_core/core/database/app_database.dart';
import 'package:mobile_flutter_core/core/firebase/analytics_service.dart';
import 'package:mobile_flutter_core/core/firebase/crash_reporter.dart';
import 'package:mobile_flutter_core/core/firebase/firebase_setup.dart';
import 'package:mobile_flutter_core/core/firebase/performance_service.dart';
import 'package:mobile_flutter_core/core/firebase/remote_config_service.dart';
import 'package:mobile_flutter_core/core/logging/app_logger.dart';
import 'package:mobile_flutter_core/core/network/network_providers.dart';
import 'package:mobile_flutter_core/core/notifications/notification_service.dart';
import 'package:mobile_flutter_core/core/notifications/push_messaging.dart';
import 'package:mobile_flutter_core/core/storage/key_value_store.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:talker/talker.dart';

/// Điểm khởi động chung cho mọi flavor.
///
/// Thứ tự khởi tạo:
/// 1. `runZonedGuarded` + binding + Talker.
/// 2. Firebase (Core, App Check, Crashlytics, Analytics, Performance,
///    Firestore, Remote Config). Chưa cấu hình thì chạy bằng bản no-op.
/// 3. Global error handlers (Talker + Crashlytics).
/// 4. Đọc cài đặt app, mở Drift (chạy migration).
/// 5. NotificationService (FCM + local notifications).
/// 6. Kiểm tra force update theo Remote Config.
/// 7. runApp.
///
/// [firebaseOptions] là `DefaultFirebaseOptions.currentPlatform` của flavor
/// (`lib/core/firebase/options/`).
Future<void> bootstrap(
  FlavorConfig config, {
  required FirebaseOptions Function() firebaseOptions,
}) async {
  // Talker tạo ngoài zone để callback lỗi của zone dùng được nó.
  final talker = createAppTalker(config);
  // Đổi sang Crashlytics khi Firebase sẵn sàng; lỗi trước đó chỉ vào Talker.
  CrashReporter crashReporter = const NoopCrashReporter();

  await runZonedGuarded<Future<void>>(
    () async {
      WidgetsFlutterBinding.ensureInitialized();
      _assertFlavorMatchesNativeBuild(config);

      final firebase = await setUpFirebase(
        options: firebaseOptions,
        config: config,
        talker: talker,
      );
      crashReporter = firebase.crashReporter;
      _registerErrorHandlers(talker, crashReporter);

      final startup = await firebase.performance.trace(
        'app_startup',
        () => _prepare(config, talker, firebase),
      );

      talker.info('Bootstrap done (${config.flavor.name})');
      runApp(UncontrolledProviderScope(container: startup, child: const App()));
    },
    (error, stack) {
      talker.handle(error, stack, 'Uncaught zone error');
      unawaited(crashReporter.recordError(error, stack, fatal: true));
    },
  );
}

Future<ProviderContainer> _prepare(
  FlavorConfig config,
  Talker talker,
  FirebaseServices firebase,
) async {
  final keyValueStore = SharedPreferencesKeyValueStore(
    SharedPreferencesAsync(),
  );
  final settings = await _loadSettings(keyValueStore, talker);
  final notifications = await _initNotifications(firebase, talker);
  final update = await _checkForUpdate(firebase.remoteConfig, talker);

  final container = ProviderContainer(
    overrides: [
      flavorConfigProvider.overrideWithValue(config),
      talkerProvider.overrideWithValue(talker),
      keyValueStoreProvider.overrideWithValue(keyValueStore),
      initialAppSettingsProvider.overrideWithValue(settings),
      firebaseEnabledProvider.overrideWithValue(firebase.enabled),
      crashReporterProvider.overrideWithValue(firebase.crashReporter),
      analyticsServiceProvider.overrideWithValue(firebase.analytics),
      remoteConfigProvider.overrideWithValue(firebase.remoteConfig),
      performanceServiceProvider.overrideWithValue(firebase.performance),
      notificationServiceProvider.overrideWithValue(notifications),
      appUpdateProvider.overrideWithValue(update),
    ],
    observers: [createRiverpodLogger(talker, config)],
    // Tắt auto-retry của Riverpod 3: tầng network đã retry (dio_smart_retry)
    // đúng loại lỗi; retry thêm ở provider sẽ gọi API lặp lại khi lỗi 4xx.
    retry: (_, _) => null,
  );

  await _openDatabase(container, talker);
  return container;
}

void _registerErrorHandlers(Talker talker, CrashReporter crashReporter) {
  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    talker.handle(details.exception, details.stack, 'FlutterError');
    unawaited(crashReporter.recordFlutterError(details, fatal: true));
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    talker.handle(error, stack, 'PlatformDispatcher error');
    unawaited(crashReporter.recordError(error, stack, fatal: true));
    return true;
  };
}

/// Đọc sẵn cài đặt trước frame đầu tiên để không bị nháy theme/ngôn ngữ.
Future<AppSettings> _loadSettings(KeyValueStore store, Talker talker) async {
  try {
    return await AppSettingsStorage(store).load();
  } on Object catch (error, stack) {
    talker.handle(error, stack, 'Failed to load settings, using defaults');
    return const AppSettings();
  }
}

/// Local notification luôn bật; push chỉ khi Firebase đã cấu hình. Lỗi khởi
/// tạo không chặn app (thông báo có thể không hiện, app vẫn dùng được).
Future<NotificationService> _initNotifications(
  FirebaseServices firebase,
  Talker talker,
) async {
  final PushMessaging push;
  if (firebase.enabled) {
    final messaging = FirebasePushMessaging(FirebaseMessaging.instance);
    FirebasePushMessaging.registerBackgroundHandler();
    push = messaging;
    try {
      await messaging.configureForegroundPresentation();
    } on Object catch (error, stack) {
      talker.handle(error, stack, 'FCM foreground options failed');
    }
  } else {
    push = const UnavailablePushMessaging();
  }

  final service = AppNotificationService(
    plugin: FlutterLocalNotificationsPlugin(),
    push: push,
    talker: talker,
  );
  try {
    await service.initialize();
  } on Object catch (error, stack) {
    talker.handle(error, stack, 'Failed to initialize notifications');
  }
  return service;
}

/// So version hiện tại với `min_app_version` (Remote Config đã fetch trong
/// `setUpFirebase`; chưa có Firebase thì dùng giá trị mặc định, không chặn).
Future<AppUpdateStatus> _checkForUpdate(
  RemoteConfigService remoteConfig,
  Talker talker,
) async {
  try {
    final info = await PackageInfo.fromPlatform();
    final status = AppUpdateStatus.fromRemoteConfig(
      remoteConfig,
      currentVersion: info.version,
    );
    if (status.isRequired) {
      talker.warning(
        'Update required: ${status.currentVersion} < ${status.minimumVersion}',
      );
    }
    return status;
  } on Object catch (error, stack) {
    talker.handle(error, stack, 'Update check failed');
    return AppUpdateStatus.none;
  }
}

/// Mở DB, chạy migration và dọn HTTP cache của schema version cũ trước khi
/// có UI. Nếu lỗi thì chỉ log rồi vẫn
/// cho app chạy: lỗi sẽ hiện lại (qua ErrorView) ở feature nào dùng DB.
Future<void> _openDatabase(ProviderContainer container, Talker talker) async {
  try {
    await container.read(appDatabaseProvider).customSelect('SELECT 1').get();
    final purged = await container
        .read(httpCacheManagerProvider)
        .purgeOutdatedVersions();
    if (purged > 0) talker.info('Purged $purged outdated HTTP cache entries');
  } on Object catch (error, stack) {
    talker.handle(error, stack, 'Failed to open database');
  }
}

/// Bắt lỗi chạy nhầm cặp `--flavor` và `-t lib/main_<flavor>.dart`
/// (ví dụ build prod nhưng entrypoint là dev).
void _assertFlavorMatchesNativeBuild(FlavorConfig config) {
  if (appFlavor != null && appFlavor != config.flavor.name) {
    throw StateError(
      'Native flavor "$appFlavor" không khớp entrypoint '
      '"${config.flavor.name}". Kiểm tra lại --flavor và -t.',
    );
  }
}
