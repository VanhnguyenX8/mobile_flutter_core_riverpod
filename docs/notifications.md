# Notifications

Một cổng duy nhất là `NotificationService` (`lib/core/notifications/notification_service.dart`).
Nó kết hợp:

- **Push** (`firebase_messaging`): chỉ có khi Firebase đã cấu hình (xem [firebase.md](firebase.md)).
- **Local notification** (`flutter_local_notifications`): luôn chạy, kể cả khi chưa có Firebase.

```
lib/core/notifications/
  notification_payload.dart     # payload điều hướng (freezed), encode/decode
  notification_channel.dart     # 4 Android channel
  push_messaging.dart           # interface FCM, background handler
  notification_service.dart     # quyền, show, schedule, topic, token
  notification_topics.dart      # topic user bật/tắt (lưu trong KeyValueStore)
  push_token_registrar.dart     # đồng bộ FCM token với backend
lib/app/notifications/
  notification_router.dart      # payload -> typed route
  notification_coordinator.dart # tap -> router.go, luồng xin quyền
  notification_permission.dart  # giải thích trước khi xin quyền
  session_effects.dart          # đăng nhập/đăng xuất -> token, topic, user id
```

## Luồng nhận và mở notification

| Trạng thái app | Push tới | User bấm |
| --- | --- | --- |
| Foreground | `onMessage` → app tự hiện local notification (cùng channel, payload) | `onDidReceiveNotificationResponse` → `taps` |
| Background | Hệ thống hiện (message có `notification`) hoặc `firebaseMessagingBackgroundHandler` hiện local notification (message chỉ có `data`) | `onMessageOpenedApp` → `taps` |
| Terminated | Như background | `getInitialMessage` / `getNotificationAppLaunchDetails` → `takeLaunchPayload()` |

`NotificationCoordinator` (trong `MaterialApp.builder`) nghe `taps` và gọi `router.go(...)`.
Payload mở app từ trạng thái terminated được xử lý sau frame đầu tiên. Nếu chưa đăng nhập,
redirect của router đưa sang Login (`?from=`) rồi quay lại đúng trang.

Background handler là hàm top-level `@pragma('vm:entry-point')` và chạy trong isolate riêng:
không có Riverpod, không có state của app. Chỉ làm việc nhẹ ở đó.

## Payload

Backend gửi trong `data` của FCM message (mọi value là chuỗi):

```json
{
  "message": {
    "token": "<fcm-token>",
    "notification": { "title": "Giảm giá 20%", "body": "Chỉ hôm nay" },
    "android": { "notification": { "channel_id": "promotion" } },
    "data": { "type": "product", "id": "42" }
  }
}
```

| `type` | Key khác | Mở |
| --- | --- | --- |
| `product` | `id` | `/products/:id` |
| `route` (hoặc bất kỳ) | `route` | Đường dẫn nội bộ đó (phải bắt đầu bằng `/`, không nhận link ngoài) |

Message chỉ có `data` (không có khối `notification`) phải có thêm `title` và có thể có `body`,
`channel` trong `data`, để app tự hiện notification.

Thêm loại mới: thêm hằng vào `NotificationTypes` và một nhánh trong `notificationLocation()`,
rồi viết test trong `test/app/notifications/notification_router_test.dart`.

## Android channels

| Id | Tên | Importance | Dùng cho |
| --- | --- | --- | --- |
| `default` | General | default | Thông báo thường, local mặc định |
| `high_importance` | Important | high (heads-up) | Push không ghi channel, reminder |
| `chat` | Messages | high | Tin nhắn |
| `promotion` | Promotions | low | Khuyến mãi |

`AndroidManifest.xml` đặt `default_notification_channel_id = high_importance`. Android giữ
cấu hình của channel đã tạo: muốn đổi importance thì tạo channel với id mới.

## Quyền

- **Android 13+** (`POST_NOTIFICATIONS`): sau lần đăng nhập đầu, app hiện dialog giải thích lý
  do. User bấm "Cho phép" mới hiện popup hệ thống. Dialog chỉ hiện một lần
  (`PreferenceKeys.notificationRationaleShown`, giữ lại sau logout).
- **iOS**: xin quyền **provisional** (không có popup). Thông báo vào Notification Center ở chế
  độ im lặng, và user có thể nâng cấp ngay từ notification.
- Cài đặt → Thông báo cho phép bật lại quyền, hoặc mở cài đặt hệ thống khi đã từ chối.

## FCM token

| Khi nào | Việc |
| --- | --- |
| Đăng nhập (`Authenticated`) | `PushTokenRegistrar.register()`: `POST /devices` và nghe `onTokenRefresh` |
| Token đổi | Gửi lại `POST /devices` |
| Đăng xuất chủ động | `DELETE /devices/{token}` (khi còn access token), rồi `deleteToken()` |
| Hết phiên | Chỉ `deleteToken()` trên máy |

Contract mặc định (sửa trong `push_token_registrar.dart` theo backend thật):

```http
POST /devices
{"token": "<fcm-token>", "platform": "android" | "iOS"}

DELETE /devices/<url-encoded-token>
```

Lỗi gọi API chỉ được log, không chặn đăng nhập hay đăng xuất. Server nên xoá token khi FCM trả
`UNREGISTERED`.

> firebase_messaging 17 đánh dấu `getToken`/`onTokenRefresh`/`deleteToken` là deprecated và
> khuyến nghị gửi theo Firebase Installation ID (`register()`/`onRegistered`). Luồng đó phải
> opt-in và tắt token API. Xem ADR-0013 để biết khi nào nên chuyển.

## Topics

`NotificationTopic` gồm `product_updates` (mặc định bật) và `promotions` (mặc định tắt). Lựa
chọn được lưu theo user, bị xoá khi logout, và được subscribe lại sau mỗi lần đăng nhập (topic
gắn với token, `deleteToken()` sẽ huỷ hết topic). Server gửi tới topic bằng
`"topic": "promotions"`.

## Local notification và reminder

```dart
final service = ref.read(notificationServiceProvider);

await service.show(id: 1, title: 'Đã lưu', channel: AppNotificationChannel.general);

await service.scheduleReminder(
  id: 42,
  title: 'Nhắc nhở',
  at: DateTime.now().add(const Duration(hours: 1)),
  payload: const NotificationPayload(type: 'product', params: {'id': '42'}),
  repeat: DateTimeComponents.time, // mỗi ngày cùng giờ; bỏ đi nếu chỉ một lần
);
```

- Giờ được tính theo timezone của máy (`flutter_timezone` + `timezone`), nên vẫn đúng giờ địa
  phương qua đợt đổi giờ mùa hè.
- Chế độ `inexactAllowWhileIdle`: không cần quyền `SCHEDULE_EXACT_ALARM`, hệ thống có thể trễ
  vài phút. Nếu cần chính xác tới phút, thêm quyền và đổi sang `exactAllowWhileIdle`.
- Reminder được hẹn lại sau khi máy khởi động lại (`ScheduledNotificationBootReceiver` +
  `RECEIVE_BOOT_COMPLETED`).
- Ở dev/staging, Cài đặt → Thông báo có nút "Gửi nhắc nhở thử sau 10 giây". Bấm vào reminder
  sẽ mở lại màn Cài đặt (kiểm tra deep link).

## Cấu hình native

### Android (đã có trong repo)
- `AndroidManifest.xml`: quyền `POST_NOTIFICATIONS` và `RECEIVE_BOOT_COMPLETED`, 2 receiver
  của flutter_local_notifications, meta-data `default_notification_channel_id`.
- `build.gradle.kts`: bật core library desugaring (flutter_local_notifications yêu cầu).
- `res/raw/keep.xml`: giữ icon notification khi `shrinkResources` (release).
- Icon notification đang dùng `@mipmap/ic_launcher`. Nên thay bằng icon đơn sắc
  (`res/drawable/ic_notification.png`, nền trong suốt) rồi đổi `notificationIcon` trong
  `push_messaging.dart`.

### iOS (cần làm trên máy Mac)
1. Apple Developer → Keys → tạo **APNs Auth Key** (.p8). Tải lên Firebase Console → Project
   settings → Cloud Messaging → Apple app configuration (key id + team id), mỗi project một lần.
2. Xcode → Runner → Signing & Capabilities → thêm **Push Notifications** và
   **Background Modes** (đánh dấu *Remote notifications*; `Info.plist` đã có
   `UIBackgroundModes`).
3. `AppDelegate.swift` đã gán `UNUserNotificationCenter.current().delegate`.
4. Push không chạy trên iOS Simulator cũ. Hãy test trên máy thật, hoặc Simulator Xcode 14+ trên
   Mac Apple Silicon.

## Gửi thử

- Firebase Console → Messaging → *New campaign* → *Send test message*. App cố ý không log FCM
  token, nên hãy lấy token bằng breakpoint ở `PushTokenRegistrar._send` hoặc từ bảng devices
  của backend.
- Hoặc dùng HTTP v1 API (`POST https://fcm.googleapis.com/v1/projects/<id>/messages:send`) với
  payload ở trên.
