# ADR-0005: Dùng package `material_ui` và lint qua analysis_server_plugin

- Trạng thái: Accepted
- Ngày: 2026-12-16

## Bối cảnh
1. Từ Flutter 3.4x, Material được tách khỏi framework thành package `material_ui`
   (Cupertino thành `cupertino_ui`). `go_router` 18 đã chuyển sang dùng `material_ui`.
2. `riverpod_lint` 3.x chuyển sang `analysis_server_plugin` (khai báo trong mục `plugins:`
   của `analysis_options.yaml`) và **không còn tương thích với `custom_lint`**
   (pub không resolve được khi có cả hai).

## Quyết định
- Import `package:material_ui/material_ui.dart` thay cho `package:flutter/material.dart`.
  Code mới không dùng `flutter/material.dart`. Lệnh migrate:
  `dart fix --apply --code=migrate_design_widgets`.
- Bỏ `custom_lint`, bật `riverpod_lint` qua `plugins:`. `flutter analyze` / `dart analyze`
  tự chạy luôn các rule của riverpod_lint, không cần lệnh `custom_lint` riêng.
- `very_good_analysis` làm bộ rule nền. Tắt `public_member_api_docs` vì đây là app,
  không phải package public.

## Hệ quả
- Lệch một mục so với tech stack ban đầu (`custom_lint`), vì phiên bản mới của Riverpod buộc phải vậy.
- Localizations Material ở Phase 2 lấy từ `material_ui` theo hướng dẫn migrate của package.
