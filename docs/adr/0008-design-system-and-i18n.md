# ADR-0008: Design system bằng ThemeExtension, i18n bằng gen-l10n

- Trạng thái: Accepted
- Ngày: 2026-12-16

## Quyết định
### Design tokens
- Tokens là `ThemeExtension`: `AppColors` (màu ngữ nghĩa success/warning/info, có bản light và dark),
  `AppSpacing` (lưới 4dp), `AppRadii`, `AppTypography` (dựng từ `TextTheme` M3).
  Màu chính lấy từ `ColorScheme.fromSeed`.
- Truy cập qua extension `context.spacing`, `context.radii`, `context.appColors`,
  `context.typography`. **Không dùng số tự do** trong widget (khoảng cách, bo góc, cỡ chữ).
- `AppTheme.light()/dark()` gắn tokens vào theme và cấu hình theme cho từng component
  (button, input, card, dialog, snackbar), để widget mặc định đã đúng chuẩn.
- Component dùng chung ở `lib/shared/widgets/`: `AppButton`, `AppTextField`, `AppDialog`,
  `AppSnackbar`, `LoadingView`, `ErrorView` (có retry), `EmptyView`.
- Responsive dựa trên window size class của M3 (`compact` < 600 ≤ `medium` < 840 ≤ `expanded`),
  đo bằng `LayoutBuilder` (`ResponsiveBuilder` / `ResponsiveLayout`), không dùng `MediaQuery`
  toàn màn hình.

### i18n
- `flutter gen-l10n` với ARB ở `lib/l10n/arb` (`app_en.arb` là template, kèm `app_vi.arb`).
  Code sinh ra ở `lib/l10n/gen/`. Thư mục này nằm trong .gitignore và được sinh lại khi
  `pub get`/build (`flutter: generate: true`).
- Delegates Material/Cupertino/Widgets lấy từ `material_ui` (`GlobalMaterialLocalizations.delegates`),
  không dùng `AppLocalizations.localizationsDelegates` vì list đó trỏ tới bản
  `flutter_localizations` cũ (ADR-0005).
- Ngôn ngữ do user chọn được lưu lại. `null` nghĩa là theo hệ thống.

## Hệ quả
- Đổi thương hiệu chỉ cần sửa `AppTheme._seed` và `AppColors`.
- Thêm chuỗi: sửa cả 2 file ARB, rồi chạy `flutter gen-l10n` (hoặc `flutter pub get`).
