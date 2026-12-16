# VAI TRÒ
Bạn là Senior Flutter Architect với hơn 8 năm kinh nghiệm, đã ship nhiều app production quy mô lớn.
Nhiệm vụ: dựng một BASE PROJECT Flutter đạt chuẩn production. Team dùng nó làm khung cho mọi dự án sau này.

# NGUYÊN TẮC CHUNG
- Dùng Flutter stable và Dart 3 mới nhất. Quản lý version bằng FVM (.fvmrc).
- Mọi package phải lấy bản stable mới nhất trên pub.dev. Trước khi thêm package nào, kiểm tra nó còn được maintain (lần publish gần nhất, mức độ tương thích với Dart 3).
- Code phải compile được ngay và không để TODO rỗng. Không viết code giả.
- Tuân thủ SOLID, Clean Architecture, cấu trúc feature-first. Domain layer không được import Flutter, Dio hay Firebase.
- Mỗi quyết định kiến trúc quan trọng phải có giải thích ngắn trong docs/adr/ (Architecture Decision Record).
- Làm theo từng PHASE. Hết mỗi phase thì dừng lại, tóm tắt những gì đã làm rồi chờ tôi xác nhận mới làm tiếp.

# TECH STACK BẮT BUỘC
| Hạng mục | Thư viện |
|---|---|
| State management + DI | flutter_riverpod + riverpod_annotation + riverpod_generator (Riverpod 3) |
| Routing | go_router + go_router_builder (typed routes), redirect theo trạng thái auth |
| Model / immutable | freezed + json_serializable |
| Network | dio + retrofit + retrofit_generator |
| API cache | dio_cache_interceptor + store dùng Drift/SQLite |
| Local DB (offline-first) | drift |
| Key-value | shared_preferences (dùng SharedPreferencesAsync) |
| Lưu token bảo mật | flutter_secure_storage |
| Env / secrets | envied (bật obfuscate) |
| Logging | talker + talker_dio_logger + talker_riverpod_logger |
| Kết nối mạng | connectivity_plus + internet_connection_checker_plus |
| Retry | dio_smart_retry |
| i18n | gen-l10n (ARB), hỗ trợ vi và en |
| Ảnh | cached_network_image |
| Lint | very_good_analysis + riverpod_lint + custom_lint |
| Test | mocktail, alchemist (golden), patrol (integration) |

# FIREBASE ECOSYSTEM
Cấu hình bằng `flutterfire configure`, mỗi flavor dùng một Firebase project riêng (dev/staging/prod).
Tích hợp các dịch vụ sau:
- firebase_core: khởi tạo theo flavor.
- firebase_auth: email/password, Google, Apple Sign-In. Bọc toàn bộ sau `AuthRepository` interface.
- cloud_firestore: bật offline persistence. Truy cập qua repository, không gọi trực tiếp từ UI.
- firebase_messaging: push notification (chi tiết ở mục THÔNG BÁO).
- firebase_crashlytics: bắt cả `FlutterError.onError` lẫn `PlatformDispatcher.instance.onError`. Gắn userId khi user login.
- firebase_analytics: bọc sau `AnalyticsService` interface, tự log screen_view qua NavigatorObserver của go_router.
- firebase_remote_config: dùng cho feature flags, force update và maintenance mode. Có giá trị mặc định local.
- firebase_performance: gắn custom trace cho HTTP request qua Dio interceptor.
- firebase_app_check: debug provider ở dev, Play Integrity/App Attest ở prod.
- firebase_storage: upload/download file, có theo dõi progress.
Mọi service Firebase phải có interface trong domain hoặc core và implementation riêng, để mock được khi test.

# NETWORK & API CACHE (yêu cầu chi tiết)
1. `ApiClient` dùng Dio, interceptor xếp theo thứ tự:
   AuthInterceptor → CacheInterceptor → RetryInterceptor → ErrorInterceptor → TalkerDioLogger (chỉ bật ở dev).
2. AuthInterceptor:
   - Tự gắn access token vào request.
   - Khi gặp 401, refresh token. Dùng lock/queue để nhiều request cùng lỗi 401 chỉ refresh MỘT lần.
   - Refresh thất bại thì logout, xoá cache, điều hướng về màn Login.
3. Cache gồm 3 tầng:
   - L1 Memory: Riverpod provider có `keepAlive` + TTL (tự viết extension `cacheFor(Duration)`).
   - L2 HTTP cache: dio_cache_interceptor, tôn trọng ETag/Last-Modified/Cache-Control. Cho phép override policy theo từng request.
   - L3 Offline-first: Drift làm single source of truth cho dữ liệu quan trọng. UI watch stream từ DB, network chỉ có nhiệm vụ sync vào DB.
4. Hỗ trợ các cache policy chọn được theo từng endpoint:
   `networkOnly`, `cacheFirst`, `networkFirst`, `staleWhileRevalidate`.
5. Cache invalidation: xoá theo key, theo prefix, và xoá toàn bộ khi logout. Gắn version schema cho cache.
6. Error handling:
   - Map mọi exception sang sealed class `Failure` (NetworkFailure, ServerFailure, UnauthorizedFailure, CacheFailure, UnknownFailure).
   - Repository trả về `Result<T>` (sealed class Success/Error tự viết, không dùng dartz).
7. Pagination: base cho cursor và offset, kèm pull-to-refresh và infinite scroll.

# THÔNG BÁO (PUSH + LOCAL NOTIFICATION)
Dùng firebase_messaging kết hợp flutter_local_notifications, gom vào một `NotificationService`:
- Xin quyền đúng flow: giải thích lý do trước khi hiện popup hệ thống, xử lý Android 13+ (POST_NOTIFICATIONS) và iOS provisional.
- Tạo Android notification channels: default, high_importance, chat, promotion.
- Xử lý đủ 3 trạng thái app:
  - Foreground: `onMessage` → hiện local notification.
  - Background: `onMessageOpenedApp` → deep link.
  - Terminated: `getInitialMessage()` khi app khởi động → deep link sau khi router sẵn sàng.
- Background handler là hàm top-level, có `@pragma('vm:entry-point')`.
- Payload chuẩn hoá thành `NotificationPayload` (freezed), gồm `type`, `route`, `params`. Payload map sang typed route của go_router.
- FCM token: lấy khi login, sync lên backend, lắng nghe `onTokenRefresh`, xoá token khi logout.
- Subscribe/unsubscribe topic theo cài đặt của user.
- Có hàm schedule local notification (dùng timezone) cho reminder.
- Viết sẵn hướng dẫn cấu hình APNs (iOS) và AndroidManifest trong docs/notifications.md.

# CẤU TRÚC THƯ MỤC
lib/
├── app/            # App widget, router, theme, flavor bootstrap
├── core/
│   ├── config/     # Env, FlavorConfig, constants
│   ├── network/    # ApiClient, interceptors, cache policies
│   ├── database/   # Drift database, DAOs
│   ├── storage/    # SecureStorage, Preferences
│   ├── firebase/   # Wrapper các Firebase service
│   ├── notifications/
│   ├── error/      # Failure, Result, exception mapping
│   ├── logging/    # Talker setup
│   ├── extensions/
│   └── utils/
├── shared/         # Widget dùng chung, design system (tokens, components)
├── features/
│   ├── auth/       # data / domain / presentation
│   └── products/   # Feature mẫu minh hoạ offline-first + cache
├── l10n/
├── main_dev.dart
├── main_staging.dart
└── main_prod.dart

# UI / DESIGN SYSTEM
- Material 3, có light và dark mode. Design tokens (color, spacing, radius, typography) định nghĩa bằng ThemeExtension.
- Có sẵn component dùng chung: AppButton, AppTextField, AppDialog, AppSnackbar, LoadingView, ErrorView (có nút retry), EmptyView.
- Responsive bằng LayoutBuilder và breakpoints, không dùng magic number.
- Ở mọi màn có gọi API, banner offline hiện khi mất mạng.

# BOOTSTRAP & APP LIFECYCLE
- Mỗi `main_<flavor>.dart` gọi chung một hàm `bootstrap()`. Hàm này: chạy trong runZonedGuarded, khởi tạo Firebase, Crashlytics, Talker, Drift, NotificationService, Remote Config, sau đó mới chạy app.
- Splash: kiểm tra force update qua Remote Config, rồi kiểm tra auth state, rồi điều hướng.
- Xử lý app lifecycle: khi app resume thì refresh token và sync dữ liệu.

# BẢO MẬT
- Build release bằng `--obfuscate --split-debug-info`, upload symbols lên Crashlytics.
- Có option certificate pinning (bật/tắt theo flavor).
- Không commit secrets: .env đặt trong .gitignore, kèm file .env.example.

# CHẤT LƯỢNG & CI/CD
- analysis_options.yaml dùng very_good_analysis, không cho phép warning.
- Test mẫu: unit test cho repository (mock Dio và DB), test cho Riverpod notifier, widget test, golden test cho component, integration test cho flow login bằng patrol.
- Coverage tối thiểu 70% cho core và domain.
- GitHub Actions gồm: format check, analyze, test, build APK/IPA theo flavor. Dùng cache cho pub và build_runner.
- Có Makefile hoặc script: `make gen`, `make test`, `make run-dev`, `make build-prod`.
- Có mason brick hoặc script sinh feature mới đủ 3 layer.

# KẾ HOẠCH THỰC HIỆN THEO PHASE
1. Khởi tạo project, FVM, flavors, envied, lint, cấu trúc thư mục, bootstrap.
2. Core: error/Result, logging, storage, Drift, theme/design system, i18n.
3. Network: ApiClient, interceptors, refresh token có queue, 3 tầng cache, các policy.
4. Firebase: core, Auth, Crashlytics, Analytics, Remote Config, App Check, Performance.
5. Notifications: FCM, local notifications, deep link qua go_router.
6. Feature mẫu: auth (login/register/logout) và products (list + detail, offline-first, phân trang, pull-to-refresh).
7. Test, CI/CD, script sinh feature, README.

# ĐẦU RA CẦN CÓ
- Code đầy đủ cho từng file, kèm lệnh chạy build_runner.
- README.md gồm: cách setup, cách thêm flavor, cách thêm feature mới, sơ đồ kiến trúc (Mermaid), sơ đồ luồng cache và luồng notification.
- Hết mỗi phase, liệt kê: file đã tạo, package đã thêm, những việc tôi phải làm thủ công (ví dụ upload APNs key, thêm google-services.json).

