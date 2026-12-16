# Firebase

Firebase là **tuỳ chọn**. Repo không chứa `google-services.json`, `GoogleService-Info.plist`
hay `firebase_options_<flavor>.dart` thật. Chưa cấu hình thì app vẫn build và chạy:

| Service | Khi chưa cấu hình | Khi đã cấu hình |
| --- | --- | --- |
| Crashlytics | `NoopCrashReporter` (lỗi chỉ vào Talker) | Bắt `FlutterError.onError` + `PlatformDispatcher.onError` + lỗi của zone, gắn user id khi đăng nhập |
| Analytics | `LogAnalyticsService` (log ra Talker) | `screen_view` tự động qua `AnalyticsRouteObserver` của go_router, user id khi đăng nhập |
| Remote Config | Giá trị mặc định trong `RemoteConfigKeys.defaults` | Fetch lúc khởi động + realtime update |
| Performance | No-op | Trace `app_startup` + `PerformanceService.trace` |
| App Check | Tắt | Debug provider (dev/staging), Play Integrity / App Attest (prod) |
| Auth | REST (`AuthRepositoryImpl`) | Tuỳ `FlavorConfig.authBackend` |
| Firestore | `firestoreProvider` ném `StateError` | Offline persistence, cache không giới hạn |
| FCM | Không có push, local notification vẫn chạy | Xem [notifications.md](notifications.md) |

Code khởi tạo: `lib/core/firebase/firebase_setup.dart`, được gọi trong `lib/app/bootstrap.dart`.

## Bật Firebase cho một flavor

Mỗi flavor dùng **một Firebase project riêng** (hoặc ít nhất một app riêng), để dữ liệu
dev/staging không lẫn với prod.

1. Cài CLI: `dart pub global activate flutterfire_cli` và `firebase login`.
2. Chạy cho từng flavor (ví dụ dev):

   ```bash
   flutterfire configure \
     --project=<firebase-project-dev> \
     --out=lib/core/firebase/options/firebase_options_dev.dart \
     --platforms=android,ios \
     --android-package-name=com.example.mobile_flutter_core.dev \
     --ios-bundle-id=com.example.mobile_flutter_core.dev \
     --android-out=android/app/src/dev/google-services.json \
     --ios-out=ios/config/dev/GoogleService-Info.plist
   ```

   | Flavor | Package / bundle id | Options file |
   | --- | --- | --- |
   | dev | `com.example.mobile_flutter_core.dev` | `firebase_options_dev.dart` |
   | staging | `com.example.mobile_flutter_core.stg` | `firebase_options_staging.dart` |
   | prod | `com.example.mobile_flutter_core` | `firebase_options_prod.dart` |

   Lệnh này **ghi đè** file placeholder trong `lib/core/firebase/options/`. Không cần sửa code:
   `main_<flavor>.dart` đã truyền `DefaultFirebaseOptions.currentPlatform` vào `bootstrap`.
3. Android: `android/app/build.gradle.kts` tự bật plugin Google Services và Crashlytics khi có
   ít nhất một `google-services.json`. Flavor chưa có file chỉ bị cảnh báo lúc build.
4. iOS: thêm Run Script build phase (trước "Copy Bundle Resources") để copy plist đúng flavor:

   ```bash
   cp "${PROJECT_DIR}/config/${CONFIGURATION##*-}/GoogleService-Info.plist" \
      "${BUILT_PRODUCTS_DIR}/${PRODUCT_NAME}.app/GoogleService-Info.plist"
   ```

   (Configuration tên `Debug-dev`, `Release-prod`... thì `${CONFIGURATION##*-}` là tên flavor.)
   Crashlytics trên iOS cần thêm script upload dSYM, xem hướng dẫn của FlutterFire.

### Các file này có được commit không?

`firebase_options_*.dart`, `google-services.json` và `GoogleService-Info.plist` chứa API key
**công khai** (định danh project, không phải secret). Bảo vệ thật nằm ở App Check, Security
Rules và giới hạn API key trên Google Cloud Console. Team có thể commit chúng, hoặc sinh lại
trong CI bằng `flutterfire configure` nếu muốn giữ repo sạch.

## App Check

- Prod: Play Integrity (Android), App Attest với fallback DeviceCheck (iOS).
- Dev/staging: debug provider. Lần đầu chạy, app in debug token ra log
  (`Enter this debug secret into the allow list...`). Thêm token đó vào
  Firebase Console → App Check → app → *Manage debug tokens*.
- Chỉ bật **enforcement** cho Firestore/Storage/Functions sau khi đã thấy request hợp lệ trong
  tab metrics, nếu không app bản cũ sẽ bị chặn.

## Auth

`FlavorConfig.authBackend` chọn backend đăng nhập:

- `AuthBackend.rest` (mặc định): backend REST (`/auth/login`, refresh token qua
  `DioTokenRefresher`).
- `AuthBackend.firebase`: `FirebaseAuthRepository` gồm email/password, Google, Apple. ID token
  của Firebase được lưu như access token, và `FirebaseTokenRefresher` lấy token mới khi API trả
  401. Backend phải xác thực Firebase ID token (Admin SDK `verifyIdToken`).

Chọn `firebase` trong `main_<flavor>.dart`:

```dart
FlavorConfig(
  ...,
  authBackend: AuthBackend.firebase,
)
```

Nếu Firebase chưa cấu hình, app tự quay về REST.

### Google Sign-In
1. Firebase Console → Authentication → Sign-in method → bật Google.
2. Android: thêm SHA-1 và SHA-256 của keystore debug và release vào app Android trên Firebase
   (`cd android && ./gradlew signingReport`), rồi tải lại `google-services.json`.
3. iOS: thêm `REVERSED_CLIENT_ID` (trong `GoogleService-Info.plist`) vào URL Types của Runner.

### Sign in with Apple
1. Bật Apple trong Firebase Authentication.
2. Xcode → Runner → Signing & Capabilities → thêm **Sign in with Apple**.
3. App Store Review yêu cầu Apple Sign-In nếu app có đăng nhập bằng mạng xã hội khác trên iOS.

## Crashlytics

- Tắt thu thập khi `kDebugMode`, nên lỗi lúc phát triển chỉ hiện trong Talker.
- Lỗi không bắt được (zone, `FlutterError`, `PlatformDispatcher`) được ghi là `fatal`.
- Ghi lỗi chủ động: `ref.read(crashReporterProvider).recordError(error, stack, reason: '...')`.
- Kiểm tra: build release và gọi `FirebaseCrashlytics.instance.crash()` một lần từ màn debug.

## Analytics

- `screen_view` được log tự động khi push/replace/pop. Tên màn là `name` của route, nếu không
  có thì dùng path (`/products/:id`), nên không gửi id thật lên Analytics.
- Event tuỳ chỉnh: `ref.read(analyticsServiceProvider).logEvent('product_created', parameters: {...})`.
- Debug: `adb shell setprop debug.firebase.analytics.app com.example.mobile_flutter_core.dev`
  rồi mở DebugView trên console.

## Remote Config và force update

| Key | Kiểu | Mặc định | Ý nghĩa |
| --- | --- | --- | --- |
| `min_app_version` | string (`1.2.0`) | `0.0.0` | App cũ hơn bị chặn ở màn "Cần cập nhật" |
| `update_url` | string | `''` | Link store cho nút "Cập nhật ngay" |

- Fetch lúc khởi động. Khoảng tối thiểu là 1 giờ ở prod và 5 phút ở dev/staging.
- `bootstrap` so `PackageInfo.version` với `min_app_version`, rồi router redirect mọi trang
  sang `/update`.
- Giá trị không hợp lệ được coi là `0`, nên cấu hình sai không chặn user.
- Thêm key mới: khai báo trong `RemoteConfigKeys` kèm giá trị trong `defaults`.

## Firestore

Chỉ truy cập qua repository (`ref.watch(firestoreProvider)` trong provider của repository),
không gọi từ UI. Offline persistence được bật sẵn, nên ghi khi offline sẽ được đồng bộ lại sau.
