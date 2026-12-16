# ADR-0012: Firebase là tuỳ chọn theo flavor

- Trạng thái: Accepted
- Ngày: 2026-12-16

## Bối cảnh
Base project tích hợp Firebase (Core, Auth, Firestore, Crashlytics, Analytics, Remote Config,
App Check, Performance, Messaging). Tuy vậy:

- Repo base chưa có Firebase project nào. Tạo `google-services.json` hay
  `GoogleService-Info.plist` giả thì `initializeApp` vẫn chạy, nhưng mọi lời gọi sau đó lỗi lúc
  runtime. File giả còn dễ bị commit nhầm hoặc bị tưởng là cấu hình thật.
- Developer mới clone repo phải chạy được app ngay, không cần quyền vào Firebase.
- Test và CI không được phụ thuộc vào Firebase.

## Quyết định
- Mỗi flavor có `lib/core/firebase/options/firebase_options_<flavor>.dart`. Bản trong repo là
  placeholder: getter `currentPlatform` ném `UnsupportedError`, giống code `flutterfire`
  sinh cho platform chưa cấu hình. Chạy `flutterfire configure` thì ghi đè file này, không phải
  sửa code nào khác.
- `setUpFirebase()` bắt `UnsupportedError` (cùng mọi lỗi khởi tạo khác) và trả về
  `FirebaseServices.disabled`: `NoopCrashReporter`, `LogAnalyticsService`,
  `DefaultsRemoteConfigService`, `NoopPerformanceService`, `UnavailablePushMessaging`.
- Mỗi service nằm sau một interface trong `core/firebase` và được inject qua Riverpod
  (`crashReporterProvider`, `analyticsServiceProvider`...). Feature không import package
  Firebase. `bootstrap` override provider theo kết quả khởi tạo.
- `firebaseEnabledProvider` cho biết Firebase có chạy hay không. Những chỗ cần Firebase thật
  (Auth backend firebase, `firestoreProvider`, `FirebaseTokenRefresher`) kiểm tra provider này
  và quay về bản REST hoặc báo lỗi rõ ràng.
- Android chỉ apply plugin Google Services và Crashlytics khi có `google-services.json`. Flavor
  thiếu file chỉ bị cảnh báo (`MissingGoogleServicesStrategy.WARN`).
- Backend đăng nhập chọn qua `FlavorConfig.authBackend` (`rest` | `firebase`). Hai bản
  implementation cùng `AuthRepository`, nên UI và router không biết bên dưới là gì.

## Hệ quả
- Clone xong chạy được ngay. CI build và test không cần secret Firebase.
- Bật Firebase cho một flavor chỉ cần chạy `flutterfire configure` (xem docs/firebase.md).
- Lỗi cấu hình Firebase không làm crash app mà chỉ log cảnh báo. Đổi lại, cấu hình sai ở prod
  có thể bị bỏ qua: hãy theo dõi log `Firebase disabled` / `Firebase init failed` trước khi
  phát hành.
- Phải giữ các bản no-op đúng với interface khi thêm method mới.
