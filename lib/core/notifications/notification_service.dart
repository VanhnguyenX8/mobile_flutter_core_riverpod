import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:mobile_flutter_core/core/notifications/notification_channel.dart';
import 'package:mobile_flutter_core/core/notifications/notification_payload.dart';
import 'package:mobile_flutter_core/core/notifications/push_messaging.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:talker/talker.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

part 'notification_service.g.dart';

enum NotificationAuthorization {
  /// Chưa hỏi (iOS), hoặc Android 13+ chưa cấp nhưng chưa từ chối hẳn.
  notDetermined,
  authorized,

  /// iOS provisional: thông báo vào Notification Center, không âm thanh.
  provisional,
  denied,
}

/// Cổng duy nhất cho notification của app: kết hợp push (FCM) và local
/// notification (flutter_local_notifications).
///
/// - Foreground push: tự hiện local notification (cùng channel/payload).
/// - Tap (foreground/background/terminated): đẩy payload qua [taps] hoặc
///   giữ ở [takeLaunchPayload] cho tới khi router sẵn sàng.
abstract interface class NotificationService {
  /// Payload của notification user vừa bấm khi app đang chạy.
  Stream<NotificationPayload> get taps;

  /// Payload đã mở app từ trạng thái terminated. Trả về một lần rồi `null`.
  NotificationPayload? takeLaunchPayload();

  /// `true` nếu có push (Firebase đã cấu hình).
  bool get pushAvailable;

  Future<NotificationAuthorization> authorization();

  /// Hiện popup xin quyền của hệ thống. App nên giải thích lý do trước (xem
  /// `app/notifications/notification_permission.dart`).
  ///
  /// [provisional] chỉ có tác dụng trên iOS: cấp quyền "im lặng" không hiện
  /// popup.
  Future<NotificationAuthorization> requestPermission({
    bool provisional = false,
  });

  /// Mở màn cài đặt thông báo của app (khi user đã từ chối).
  Future<bool> openSystemSettings();

  Future<void> show({
    required int id,
    required String title,
    String? body,
    AppNotificationChannel channel = AppNotificationChannel.general,
    NotificationPayload? payload,
  });

  /// Hẹn local notification theo giờ địa phương của máy (timezone).
  /// [repeat] lặp theo thành phần ngày giờ, ví dụ
  /// [DateTimeComponents.time] là mỗi ngày cùng giờ.
  ///
  /// Dùng chế độ inexact nên không cần quyền SCHEDULE_EXACT_ALARM; hệ thống
  /// có thể trễ vài phút.
  Future<void> scheduleReminder({
    required int id,
    required String title,
    required DateTime at,
    String? body,
    NotificationPayload? payload,
    DateTimeComponents? repeat,
  });

  Future<void> cancel(int id);
  Future<void> cancelAll();

  Future<String?> getPushToken();
  Stream<String> get onPushTokenRefresh;
  Future<void> deletePushToken();
  Future<void> subscribeToTopic(String topic);
  Future<void> unsubscribeFromTopic(String topic);
}

final class AppNotificationService implements NotificationService {
  new({required this._plugin, required this._push, required this._talker});

  final FlutterLocalNotificationsPlugin _plugin;
  final PushMessaging _push;
  final Talker _talker;
  final _taps = StreamController<NotificationPayload>.broadcast();
  final _subscriptions = <StreamSubscription<Object?>>[];
  NotificationPayload? _launchPayload;

  /// Gọi một lần trong `bootstrap`, trước `runApp`.
  Future<void> initialize() async {
    await _configureLocalTimezone();
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings(notificationIcon),
        // Không xin quyền lúc khởi tạo: xin sau khi giải thích cho user.
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
      onDidReceiveNotificationResponse: (response) =>
          _emitTap(NotificationPayload.decode(response.payload)),
    );
    await _createAndroidChannels();

    final launch = await _plugin.getNotificationAppLaunchDetails();
    if (launch?.didNotificationLaunchApp ?? false) {
      _launchPayload = NotificationPayload.decode(
        launch?.notificationResponse?.payload,
      );
    }

    if (_push.isAvailable) {
      final initial = await _push.getInitialMessage();
      if (initial != null) _launchPayload ??= initial.payload;
      _subscriptions
        ..add(_push.onForegroundMessage.listen(_showForegroundPush))
        ..add(_push.onMessageOpenedApp.listen((m) => _emitTap(m.payload)));
    }
    _talker.info('Notifications ready (push: ${_push.isAvailable})');
  }

  @override
  Stream<NotificationPayload> get taps => _taps.stream;

  @override
  NotificationPayload? takeLaunchPayload() {
    final payload = _launchPayload;
    _launchPayload = null;
    return payload;
  }

  @override
  bool get pushAvailable => _push.isAvailable;

  @override
  Future<NotificationAuthorization> authorization() async {
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        final enabled = await _android?.areNotificationsEnabled() ?? false;
        return enabled
            ? NotificationAuthorization.authorized
            : NotificationAuthorization.notDetermined;
      case TargetPlatform.iOS:
        final options = await _ios?.checkPermissions();
        return _fromDarwin(options);
      case TargetPlatform.macOS:
        final options = await _macos?.checkPermissions();
        return _fromDarwin(options);
      case TargetPlatform.fuchsia ||
          TargetPlatform.linux ||
          TargetPlatform.windows:
        return NotificationAuthorization.authorized;
    }
  }

  @override
  Future<NotificationAuthorization> requestPermission({
    bool provisional = false,
  }) async {
    final bool? granted;
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        // Android 13+ hiện popup POST_NOTIFICATIONS; bản cũ hơn luôn `true`.
        granted = await _android?.requestNotificationsPermission();
      case TargetPlatform.iOS:
        granted = await _ios?.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
          provisional: provisional,
        );
      case TargetPlatform.macOS:
        granted = await _macos?.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
          provisional: provisional,
        );
      case TargetPlatform.fuchsia ||
          TargetPlatform.linux ||
          TargetPlatform.windows:
        granted = true;
    }
    if (granted == false) return NotificationAuthorization.denied;
    return await authorization();
  }

  @override
  Future<bool> openSystemSettings() async =>
      await _plugin.openAppNotificationSettings() ?? false;

  @override
  Future<void> show({
    required int id,
    required String title,
    String? body,
    AppNotificationChannel channel = AppNotificationChannel.general,
    NotificationPayload? payload,
  }) => _plugin.show(
    id: id,
    title: title,
    body: body,
    notificationDetails: _details(channel),
    payload: payload?.encode(),
  );

  @override
  Future<void> scheduleReminder({
    required int id,
    required String title,
    required DateTime at,
    String? body,
    NotificationPayload? payload,
    DateTimeComponents? repeat,
  }) => _plugin.zonedSchedule(
    id: id,
    title: title,
    body: body,
    scheduledDate: tz.TZDateTime.from(at, tz.local),
    notificationDetails: _details(AppNotificationChannel.highImportance),
    androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    payload: payload?.encode(),
    matchDateTimeComponents: repeat,
  );

  @override
  Future<void> cancel(int id) => _plugin.cancel(id: id);

  @override
  Future<void> cancelAll() => _plugin.cancelAll();

  @override
  Future<String?> getPushToken() => _push.getToken();

  @override
  Stream<String> get onPushTokenRefresh => _push.onTokenRefresh;

  @override
  Future<void> deletePushToken() => _push.deleteToken();

  @override
  Future<void> subscribeToTopic(String topic) => _push.subscribeToTopic(topic);

  @override
  Future<void> unsubscribeFromTopic(String topic) =>
      _push.unsubscribeFromTopic(topic);

  Future<void> dispose() async {
    for (final sub in _subscriptions) {
      await sub.cancel();
    }
    await _taps.close();
  }

  Future<void> _showForegroundPush(PushMessage message) async {
    final title = message.title ?? message.data['title'];
    if (title is! String || title.isEmpty) return;
    final body = message.body ?? message.data['body'];
    try {
      await show(
        // Notification id trên Android là int 32-bit.
        id: Object.hash(title, body, DateTime.now()) & 0x7fffffff,
        title: title,
        body: body is String ? body : null,
        channel: AppNotificationChannel.fromId(message.channelId),
        payload: message.payload,
      );
    } on Object catch (error, stack) {
      _talker.handle(error, stack, 'Failed to show foreground push');
    }
  }

  void _emitTap(NotificationPayload? payload) {
    if (payload == null || _taps.isClosed) return;
    _taps.add(payload);
  }

  Future<void> _configureLocalTimezone() async {
    tz_data.initializeTimeZones();
    try {
      final local = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(local.identifier));
    } on Object catch (error, stack) {
      // Không đọc được timezone thì giữ UTC: reminder vẫn chạy, chỉ lệch giờ
      // nếu dùng `repeat` qua đợt đổi giờ mùa hè.
      _talker.handle(error, stack, 'Unknown local timezone, using UTC');
    }
  }

  Future<void> _createAndroidChannels() async {
    final android = _android;
    if (android == null) return;
    for (final channel in AppNotificationChannel.values) {
      await android.createNotificationChannel(channel.toAndroid());
    }
  }

  NotificationDetails _details(AppNotificationChannel channel) =>
      NotificationDetails(
        android: channel.toAndroidDetails(),
        iOS: const DarwinNotificationDetails(),
        macOS: const DarwinNotificationDetails(),
      );

  NotificationAuthorization _fromDarwin(NotificationsEnabledOptions? options) {
    if (options == null) return NotificationAuthorization.notDetermined;
    if (options.isProvisionalEnabled) {
      return NotificationAuthorization.provisional;
    }
    return options.isAlertEnabled
        ? NotificationAuthorization.authorized
        : NotificationAuthorization.notDetermined;
  }

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  IOSFlutterLocalNotificationsPlugin? get _ios => _plugin
      .resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin
      >();

  MacOSFlutterLocalNotificationsPlugin? get _macos => _plugin
      .resolvePlatformSpecificImplementation<
        MacOSFlutterLocalNotificationsPlugin
      >();
}

/// Override trong `bootstrap` bằng [AppNotificationService] đã `initialize`.
@Riverpod(keepAlive: true)
NotificationService notificationService(Ref ref) => throw StateError(
  'notificationServiceProvider chưa được override (xem app/bootstrap.dart).',
);
