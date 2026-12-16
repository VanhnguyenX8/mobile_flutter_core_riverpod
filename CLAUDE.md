# mobile_flutter_core

Base project Flutter production: Clean Architecture, feature-first, Riverpod 3. Đặc tả gốc ở
`README.md`, quyết định kiến trúc ở `docs/adr/`. Trả lời user bằng **tiếng Việt**.

## Toolchain
- Flutter 3.47 / Dart 3.13 (`.fvmrc`). Android: AGP 9.5, Gradle 9.9, compileSdk 37.
- Windows dev: shell mặc định là PowerShell 5.1 (không có `&&`), Git Bash cũng có.

## Lệnh thường dùng
| Việc | Lệnh |
| --- | --- |
| Sinh code (freezed, json, riverpod, retrofit, go_router, drift, envied) | `dart run build_runner build` |
| Sau khi sửa `.env.*` | `dart run build_runner clean` rồi `build` (envied không theo dõi `.env`) |
| Sau khi sửa ARB | `flutter gen-l10n` |
| Kiểm tra | `dart format lib test` → `flutter analyze --fatal-infos` → `flutter test` |
| Chạy | `flutter run --flavor dev -t lib/main_dev.dart` (flavor: dev, staging, prod) |
| Build | `flutter build apk --debug --flavor dev -t lib/main_dev.dart` |
| Migration DB | xem `docs/database.md` (`dart run drift_dev make-migrations`) |

Một thay đổi chỉ được coi là xong khi: analyze **không có issue nào** (kể cả info) và test pass.
Dùng skill `verify` để chạy đủ chuỗi.

## Cú pháp Dart 3.13 (khác các bản cũ, phải dùng đúng)
- Constructor: `const new(...)`, `new(this._x)`; named: `factory fromJson(...)`, `const new _()`.
  Factory không tên: `factory(Dio dio) = _X;` (**không** phải `factory new`).
- Private named param được phép: `new({required this._repo})`.
- freezed 4: `@freezed abstract class X with _$X { const factory({...}) = _X; }`; có method
  riêng thì thêm `const new _();`.
- Enum constructor: `new(...)` (không `const`).

## Kiến trúc (bắt buộc)
```
lib/
  app/        router, bootstrap, theme, settings, notifications (ghép các feature)
  core/       hạ tầng dùng chung: error, network, database, storage, firebase, notifications
  shared/     design system, widgets, extensions, forms
  features/<x>/{domain, data, presentation}
```
- `domain/` thuần Dart: **không** import Flutter, Dio, Firebase, Drift, Riverpod.
- Repository trả `Result<T>` (`Success`/`Err`). Lỗi là `Failure` sealed. Data layer bọc lời gọi bằng
  `guard(() => ...)` (`core/error/failure_mapper.dart`).
- Page của feature **không import routes**: nhận callback điều hướng (`onOpen`, `onSaved`).
  Chỉ `app/router/routes.dart` biết mọi page.
- Feature không import feature khác (ngoại lệ đã có: `AuthSession` dùng bởi `app/`).
- Firebase là tuỳ chọn (ADR-0012): mọi service Firebase đứng sau interface trong `core/firebase`
  và có bản no-op. Không gọi `FirebaseX.instance` ngoài `core/firebase`, `core/notifications`,
  và repository Firebase.
- Notification đi qua `NotificationService` (ADR-0013); deep link map ở
  `app/notifications/notification_router.dart`.

## Riverpod 3
- Dùng generator `@riverpod` / `@Riverpod(keepAlive: true)`; không viết provider tay.
- Provider cấu hình (`flavorConfigProvider`, `notificationServiceProvider`...) ném lỗi mặc định
  và được override trong `app/bootstrap.dart`.
- Auto-retry đã tắt (`retry: (_, _) => null`) ở bootstrap và **trong mọi test** dùng
  `ProviderContainer`/`ProviderScope`.
- `ref.exists` deprecated → `ref.read(provider.exists)`. Sau `await` trong notifier kiểm tra
  `ref.mounted`.

## Network
Interceptor: Auth → Cache → Retry → Error → TalkerDioLogger (dev). Chọn cache policy theo
`docs/network.md`; dữ liệu đã lưu vào Drift thì dùng `AppCachePolicy.networkOnly`.
Request không cần token: `@Extra({skipAuthExtraKey: true})`.

## UI
- Import Material từ `package:material_ui/material_ui.dart` (không phải `flutter/material.dart`).
- Màu/spacing/typography qua `context.spacing`, `context.typography`, `context.appColors`
  (`shared/design_system`). Không hard-code màu, số px rời rạc.
- Mọi chuỗi hiển thị qua `context.l10n`, thêm vào **cả** `app_en.arb` và `app_vi.arb`.
- Widget dùng chung: `AppButton`, `AppTextField`, `AppDialog`, `AppSnackbar`, `ErrorView`,
  `EmptyView`, `PaginatedListView`.

## Comment và tài liệu
- Comment, doc comment, docs, ADR viết **tiếng Việt**; tên code, commit message, log tiếng Anh.
- Chi tiết: `.claude/rules/comments.md`.

## Không được làm
- Sửa file sinh tự động (`*.g.dart`, `*.freezed.dart`, `lib/l10n/gen/`, `drift_schemas/`) — hook
  sẽ chặn. Sửa file nguồn rồi chạy generator.
- Đọc/sửa `.env.dev|staging|prod`, keystore, `key.properties`; tạo cấu hình Firebase giả.
- Để `TODO` rỗng, code giả, `// ignore:` không kèm lý do (lint `document_ignores`).
- Hạ lint, sửa `analysis_options.yaml` để né lỗi.

## Tài liệu chi tiết
`docs/network.md`, `docs/database.md`, `docs/flavors.md`, `docs/firebase.md`,
`docs/notifications.md`, `docs/adr/`. Rule theo thư mục: `.claude/rules/`. Skill, subagent, hook:
`docs/claude-code.md`.
