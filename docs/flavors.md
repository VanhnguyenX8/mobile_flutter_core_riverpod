# Flavors

| Flavor | Entrypoint | Android applicationId | Env file |
|---|---|---|---|
| dev | `lib/main_dev.dart` | `com.example.mobile_flutter_core.dev` | `.env.dev` |
| staging | `lib/main_staging.dart` | `com.example.mobile_flutter_core.stg` | `.env.staging` |
| prod | `lib/main_prod.dart` | `com.example.mobile_flutter_core` | `.env.prod` |

## Chạy

```bash
cp .env.example .env.dev   # tương tự cho staging, prod
fvm flutter pub get
fvm dart run build_runner build --delete-conflicting-outputs
fvm flutter run --flavor dev -t lib/main_dev.dart
```

Release:

```bash
fvm flutter build apk --flavor prod -t lib/main_prod.dart \
  --obfuscate --split-debug-info=build/symbols/prod
```

## Android
Đã cấu hình trong `android/app/build.gradle.kts` (`productFlavors`). Tên app lấy từ
`resValue app_name`. Release signing đọc từ `android/key.properties`:

```properties
storeFile=/absolute/path/upload-keystore.jks
storePassword=...
keyAlias=upload
keyPassword=...
```

## iOS (làm thủ công trong Xcode)
Không sửa tay được `project.pbxproj` một cách an toàn, nên cấu hình iOS cần làm trong Xcode:

1. Mở `ios/Runner.xcworkspace`, chọn project **Runner** → tab *Info* → *Configurations*.
2. Duplicate từng configuration thành: `Debug-dev`, `Release-dev`, `Profile-dev`,
   `Debug-staging`, `Release-staging`, `Profile-staging`, `Debug-prod`, `Release-prod`, `Profile-prod`.
   Mỗi cái dùng base config tương ứng (`Debug.xcconfig` / `Release.xcconfig`).
3. *Product → Scheme → Manage Schemes*: duplicate `Runner` thành 3 scheme `dev`, `staging`, `prod`
   (đánh dấu *Shared*). Trong mỗi scheme, gán Run/Test/Analyze = `Debug-<flavor>`,
   Profile = `Profile-<flavor>`, Archive = `Release-<flavor>`.
4. Target **Runner** → *Build Settings*:
   - `PRODUCT_BUNDLE_IDENTIFIER`: `…​.dev` / `…​.stg` / bundle gốc theo configuration.
   - Thêm User-Defined `APP_DISPLAY_NAME` = `Core Dev` / `Core Staging` / `Core`.
5. `ios/Runner/Info.plist`: đặt `CFBundleDisplayName` = `$(APP_DISPLAY_NAME)`.
6. Phase 4: mỗi flavor có `GoogleService-Info.plist` riêng (copy theo configuration bằng build phase script).

## Thêm flavor mới (ví dụ `uat`)
1. Thêm giá trị vào `enum Flavor` (`lib/core/config/flavor.dart`).
2. Tạo `.env.uat` và `lib/core/config/env/env_uat.dart` (copy từ `env_staging.dart`, đổi path/class).
3. Tạo `lib/main_uat.dart`.
4. Android: thêm `create("uat") { … }` trong `productFlavors`.
5. iOS: lặp lại bước 2–4 ở trên cho `uat`.
6. Chạy lại build_runner.
