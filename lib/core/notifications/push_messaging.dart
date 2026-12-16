import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:mobile_flutter_core/core/notifications/notification_channel.dart';
import 'package:mobile_flutter_core/core/notifications/notification_payload.dart';

/// Một push message, tách khỏi kiểu của firebase_messaging.
@immutable
final class PushMessage {
  const new({this.title, this.body, this.channelId, this.data = const {}});

  factory fromRemote(RemoteMessage message) => PushMessage(
    title: message.notification?.title,
    body: message.notification?.body,
    channelId:
        message.notification?.android?.channelId ??
        message.data['channel'] as String?,
    data: message.data,
  );

  final String? title;
  final String? body;
  final String? channelId;
  final Map<String, dynamic> data;

  NotificationPayload get payload => NotificationPayload.fromRemoteData(data);
}

/// Nguồn push notification từ server (FCM). Quyền hiển thị thông báo do
/// `NotificationService` xin qua flutter_local_notifications, dùng chung cho
/// cả push và local notification.
abstract interface class PushMessaging {
  /// `false` khi chưa cấu hình Firebase: token luôn `null`, stream rỗng.
  bool get isAvailable;

  /// Message tới khi app đang mở (foreground).
  Stream<PushMessage> get onForegroundMessage;

  /// User bấm notification khi app ở background.
  Stream<PushMessage> get onMessageOpenedApp;

  /// Message đã mở app từ trạng thái terminated (chỉ trả về một lần).
  Future<PushMessage?> getInitialMessage();

  Future<String?> getToken();
  Stream<String> get onTokenRefresh;

  /// Huỷ token hiện tại (logout): server không gửi được tới máy này nữa và
  /// mọi topic đã subscribe cũng mất theo token.
  Future<void> deleteToken();

  Future<void> subscribeToTopic(String topic);
  Future<void> unsubscribeFromTopic(String topic);
}

final class FirebasePushMessaging implements PushMessaging {
  new(this._messaging);

  final FirebaseMessaging _messaging;

  /// Đăng ký [firebaseMessagingBackgroundHandler]. Gọi sau
  /// `Firebase.initializeApp` và trước `runApp`.
  static void registerBackgroundHandler() =>
      FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

  /// iOS: không để hệ thống tự hiện notification khi app đang mở, app tự hiện
  /// bằng local notification (giống Android) để xử lý tap thống nhất.
  Future<void> configureForegroundPresentation() =>
      _messaging.setForegroundNotificationPresentationOptions();

  @override
  bool get isAvailable => true;

  @override
  Stream<PushMessage> get onForegroundMessage =>
      FirebaseMessaging.onMessage.map(PushMessage.fromRemote);

  @override
  Stream<PushMessage> get onMessageOpenedApp =>
      FirebaseMessaging.onMessageOpenedApp.map(PushMessage.fromRemote);

  @override
  Future<PushMessage?> getInitialMessage() async {
    final message = await _messaging.getInitialMessage();
    return message == null ? null : PushMessage.fromRemote(message);
  }

  // firebase_messaging 17 khuyến nghị `register()`/`onRegistered` (gửi theo
  // Firebase Installation ID). Luồng đó phải opt-in trong manifest/Info.plist,
  // tắt hẳn token API và cần backend gửi theo FID, nên base vẫn dùng FCM
  // token. Chuyển sang FID chỉ cần sửa 3 hàm dưới (xem ADR-0013).

  @override
  // Token API: xem ghi chú phía trên.
  // ignore: deprecated_member_use
  Future<String?> getToken() => _messaging.getToken();

  @override
  // Token API: xem ghi chú phía trên.
  // ignore: deprecated_member_use
  Stream<String> get onTokenRefresh => _messaging.onTokenRefresh;

  @override
  // Token API: xem ghi chú phía trên.
  // ignore: deprecated_member_use
  Future<void> deleteToken() => _messaging.deleteToken();

  @override
  Future<void> subscribeToTopic(String topic) =>
      _messaging.subscribeToTopic(topic);

  @override
  Future<void> unsubscribeFromTopic(String topic) =>
      _messaging.unsubscribeFromTopic(topic);
}

/// Dùng khi Firebase chưa cấu hình: app vẫn có local notification.
final class UnavailablePushMessaging implements PushMessaging {
  const new();

  @override
  bool get isAvailable => false;

  @override
  Stream<PushMessage> get onForegroundMessage => const Stream.empty();

  @override
  Stream<PushMessage> get onMessageOpenedApp => const Stream.empty();

  @override
  Future<PushMessage?> getInitialMessage() async => null;

  @override
  Future<String?> getToken() async => null;

  @override
  Stream<String> get onTokenRefresh => const Stream.empty();

  @override
  Future<void> deleteToken() async {}

  @override
  Future<void> subscribeToTopic(String topic) async {}

  @override
  Future<void> unsubscribeFromTopic(String topic) async {}
}

/// Xử lý push khi app ở background/terminated, chạy trong isolate riêng
/// (không có Riverpod, không có state của app).
///
/// Message có khối `notification` được hệ thống tự hiển thị. Message chỉ có
/// `data` thì tự hiện local notification, với payload để tap vẫn deep link.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // Isolate mới: khởi tạo lại Firebase từ cấu hình native
  // (google-services.json / GoogleService-Info.plist).
  await Firebase.initializeApp();
  if (message.notification != null) return;

  final push = PushMessage.fromRemote(message);
  final title = push.data['title'];
  if (title is! String || title.isEmpty) return;

  final plugin = FlutterLocalNotificationsPlugin();
  await plugin.initialize(
    settings: const InitializationSettings(
      android: AndroidInitializationSettings(notificationIcon),
      iOS: DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      ),
    ),
  );
  final body = push.data['body'];
  final channel = AppNotificationChannel.fromId(push.channelId);
  await plugin.show(
    id: message.messageId.hashCode & 0x7fffffff,
    title: title,
    body: body is String ? body : null,
    notificationDetails: NotificationDetails(
      android: channel.toAndroidDetails(),
      iOS: const DarwinNotificationDetails(),
    ),
    payload: push.payload.encode(),
  );
}

/// Icon nhỏ của notification trên Android (resource trong `res/mipmap`).
const notificationIcon = '@mipmap/ic_launcher';
