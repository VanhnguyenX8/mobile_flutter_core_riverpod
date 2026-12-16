import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// Android notification channel của app. Tạo một lần lúc khởi động; user
/// tắt/bật từng channel trong cài đặt hệ thống.
///
/// Đổi [importance] của channel đã tạo không có tác dụng trên máy đã cài
/// (Android giữ cấu hình cũ): muốn đổi thì tạo channel với id mới.
enum AppNotificationChannel {
  general(
    id: 'default',
    name: 'General',
    description: 'General notifications',
    importance: Importance.defaultImportance,
  ),
  highImportance(
    id: 'high_importance',
    name: 'Important',
    description: 'Important alerts shown as heads-up notifications',
    importance: Importance.high,
  ),
  chat(
    id: 'chat',
    name: 'Messages',
    description: 'Chat messages',
    importance: Importance.high,
  ),
  promotion(
    id: 'promotion',
    name: 'Promotions',
    description: 'Offers and promotions',
    importance: Importance.low,
  );

  new({
    required this.id,
    required this.name,
    required this.description,
    required this.importance,
  });

  final String id;
  final String name;
  final String description;
  final Importance importance;

  /// Channel theo id gửi từ backend (`android.notification.channel_id` hoặc
  /// `data.channel`). Không khớp thì dùng [highImportance] (giống meta-data
  /// `default_notification_channel_id` trong AndroidManifest).
  static AppNotificationChannel fromId(String? id) => values.firstWhere(
    (channel) => channel.id == id,
    orElse: () => highImportance,
  );

  AndroidNotificationChannel toAndroid() => AndroidNotificationChannel(
    id,
    name,
    description: description,
    importance: importance,
  );

  AndroidNotificationDetails toAndroidDetails() => AndroidNotificationDetails(
    id,
    name,
    channelDescription: description,
    importance: importance,
    priority: importance.value >= Importance.high.value
        ? Priority.high
        : Priority.defaultPriority,
  );
}
