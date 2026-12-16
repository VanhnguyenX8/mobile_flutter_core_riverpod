# ADR-0002: Clean Architecture + cấu trúc feature-first

- Trạng thái: Accepted
- Ngày: 2026-12-16

## Bối cảnh
App lớn dần thì cấu trúc layer-first (`lib/models`, `lib/screens`...) khiến một feature
bị rải khắp nơi, khó xoá, khó giao cho một người phụ trách.

## Quyết định
- `lib/features/<feature>/{data,domain,presentation}`: mỗi feature đóng gói đủ 3 layer.
- `lib/core/`: hạ tầng dùng chung (network, database, storage, firebase, error...).
- `lib/shared/`: design system và widget dùng chung.
- `lib/app/`: App widget, router, theme, bootstrap.
- Quy tắc phụ thuộc: `presentation → domain ← data`. **Domain là Dart thuần**:
  không import Flutter, Dio, Drift hay Firebase. Domain chỉ chứa entity, interface
  repository, use case, cùng `Result`/`Failure` từ `core/error` (cũng là Dart thuần).
- Feature không import trực tiếp lẫn nhau. Phần cần chia sẻ được đưa lên `core` hoặc `shared`.

## Hệ quả
- Test domain không cần Flutter binding, chạy nhanh.
- Nhiều file hơn với feature nhỏ. Script sinh feature (Phase 7) giảm bớt boilerplate này.
