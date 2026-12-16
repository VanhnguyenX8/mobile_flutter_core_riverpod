# ADR-0004: Flavor dev/staging/prod và quản lý secrets bằng envied

- Trạng thái: Accepted
- Ngày: 2026-12-16

## Bối cảnh
Mỗi môi trường có backend, Firebase project, app id và secrets riêng. Ba bản dev,
staging, prod phải cài song song được trên cùng một máy.

## Quyết định
- 3 flavor: `dev`, `staging`, `prod`. Native: Android `productFlavors` (app id suffix
  `.dev`, `.stg`), iOS scheme và build configuration cùng tên.
- 3 entrypoint `lib/main_<flavor>.dart` cùng gọi `bootstrap(FlavorConfig)`.
- Secrets đọc bằng `envied` từ `.env.<flavor>`, bật `obfuscate: true`. Mỗi flavor có
  một class envied riêng, và mỗi entrypoint **chỉ import class của flavor mình**, nên
  tree-shaking loại secrets của flavor khác khỏi binary.
- `.env.*` và `lib/core/config/env/*.g.dart` không commit. Repo chỉ commit `.env.example`.
  CI tạo `.env.<flavor>` từ GitHub Secrets rồi mới chạy build_runner.
- `bootstrap()` so `appFlavor` (từ `--flavor`) với flavor của entrypoint, và ném lỗi
  nếu lệch, để tránh build prod bằng cấu hình dev.

## Hệ quả
- Obfuscate chỉ làm *khó* trích xuất hơn, không bảo mật tuyệt đối. Secret thật sự nhạy cảm
  (private key...) phải nằm ở backend.
- Chạy app luôn cần cả `--flavor` lẫn `-t` (gói sẵn trong Makefile ở Phase 7).

## Phương án đã loại
- `--dart-define-from-file`: giá trị nằm dạng plain text trong binary, không obfuscate.
