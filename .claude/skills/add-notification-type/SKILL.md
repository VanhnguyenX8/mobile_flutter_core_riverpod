---
name: add-notification-type
description: Thêm một loại push/local notification mới mở đúng màn hình (deep link), gồm mapping payload → typed route, test và tài liệu contract cho backend. Dùng khi user muốn "bấm thông báo mở màn X" hoặc thêm loại thông báo mới.
argument-hint: "<type> <màn hình đích>"
---

# Loại notification mới: $ARGUMENTS

Kiến trúc: `docs/notifications.md`, ADR-0013.

1. Route đích phải là typed route có sẵn trong `lib/app/router/routes.dart` (thêm nếu chưa có).
2. `lib/app/notifications/notification_router.dart`:
   - Thêm hằng vào `NotificationTypes` (`static const order = 'order';`).
   - Thêm nhánh trong `notificationLocation()`; parse tham số từ `payload.params` an toàn
     (`int.tryParse`), sai thì rơi xuống fallback `route`.
3. Test trong `test/app/notifications/notification_router_test.dart`: payload đúng, thiếu/sai
   tham số.
4. Channel Android: chọn trong `AppNotificationChannel` (thêm channel mới cần id mới và cập nhật
   bảng trong docs).
5. Cập nhật bảng payload trong `docs/notifications.md` (contract cho backend), ví dụ JSON FCM.
6. Local notification gửi từ app: `NotificationService.show(..., payload: NotificationPayload(type:
   NotificationTypes.order, params: {'id': '$id'}))`.
7. Skill `verify`.
