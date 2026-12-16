# ADR-0013: Notification: một service cho push và local

- Trạng thái: Accepted
- Ngày: 2026-12-16

## Bối cảnh
App cần push (FCM) để server chủ động báo tin, và local notification để nhắc nhở. Hai package
`firebase_messaging` và `flutter_local_notifications` có API và luồng tap khác nhau theo trạng
thái app (foreground, background, terminated). Push còn phải chạy được khi chưa có Firebase
(ADR-0012).

## Quyết định
- Một interface `NotificationService` là cổng duy nhất cho UI và feature. Bản implementation
  `AppNotificationService` kết hợp `PushMessaging` (FCM, hoặc `UnavailablePushMessaging` khi
  không có Firebase) với `flutter_local_notifications`.
- Push tới lúc foreground được app **tự hiện bằng local notification**, kể cả trên iOS (tắt
  presentation mặc định của FCM). Nhờ vậy mọi tap đều đi qua cùng một payload
  (`NotificationPayload`) và cùng một luồng điều hướng.
- Quyền thông báo xin qua `flutter_local_notifications` cho cả hai nguồn. Android 13+ luôn có
  dialog giải thích trước popup hệ thống. iOS xin provisional sau khi đăng nhập.
- Payload → route là hàm thuần `notificationLocation()` ở tầng `app/`: chỉ tầng app biết typed
  route, còn core không phụ thuộc router. Route tự do chỉ nhận đường dẫn nội bộ.
- Vòng đời token gắn với phiên đăng nhập (`sessionEffectsProvider`): đăng nhập thì đăng ký,
  đăng xuất chủ động thì xoá phía server trước khi xoá access token, hết phiên thì chỉ huỷ token
  trên máy (không còn quyền gọi API).
- Vẫn dùng **FCM registration token** (`getToken`/`onTokenRefresh`/`deleteToken`), dù
  firebase_messaging 17 đã đánh dấu deprecated. Luồng thay thế (`register()`/`onRegistered`,
  gửi theo Firebase Installation ID) phải opt-in trong manifest/Info.plist, tắt hẳn token API và
  cần backend gửi theo FID. Phần lớn backend (Admin SDK `send` với `token`) chưa làm vậy. Toàn
  bộ lời gọi deprecated nằm trong `FirebasePushMessaging`. Khi chuyển sang FID chỉ sửa class này
  và đổi tên field trong contract `/devices`.
- Reminder dùng `zonedSchedule` theo timezone của máy, chế độ `inexactAllowWhileIdle`, nên
  không cần quyền exact alarm (Play Store hạn chế quyền này).

## Hệ quả
- Feature chỉ gọi `notificationServiceProvider`. Test override bằng `FakeNotificationService`
  (`test/helpers/fakes.dart`).
- Thêm loại deep link chỉ cần sửa `notificationLocation()` và test của nó.
- Background handler chạy trong isolate riêng, không dùng được provider. Logic ở đó phải tự đủ
  và nhẹ.
- Thời điểm của reminder có thể lệch vài phút. Muốn chính xác tới phút phải thêm quyền
  `SCHEDULE_EXACT_ALARM` và xử lý trường hợp user từ chối.
